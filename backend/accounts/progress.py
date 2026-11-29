"""Bounded beer/companion transactions; geometry is checked by trusted Godot."""
import hashlib
import json
import math
import uuid

from django.http import JsonResponse

from .authority import lease, private, valid_session
from .models import Character, GameActionReceipt
from .places import valid_position
from .views import character_json


def identifier(value):
    if not isinstance(value, str):
        raise ValueError()
    return uuid.UUID(value)


@private
def action(request, data):
    if not lease(data):
        return JsonResponse({"error": "authority_lost"}, status=409)
    character = Character.objects.select_for_update().select_related("account").get(pk=data["character_id"])
    if character.generation != data["generation"] or not valid_session(character.active_session, character.account):
        return JsonResponse({"error": "session_replaced"}, status=409)
    command_id = identifier(data["command_id"])
    kind, payload = data["action"], data.get("payload", {})
    if not isinstance(kind, str) or not isinstance(payload, dict):
        raise ValueError()
    digest = hashlib.sha256(json.dumps([kind, payload], sort_keys=True, allow_nan=False).encode()).hexdigest()
    receipt = GameActionReceipt.objects.filter(character=character, command_id=command_id).first()
    if receipt:
        if receipt.generation != character.generation or receipt.digest != digest:
            return JsonResponse({"error": "command_conflict"}, status=409)
        return JsonResponse({"character": character_json(character), **receipt.result})
    if type(data.get("revision")) is not int or data["revision"] != character.revision:
        return JsonResponse({"error": "stale_state"}, status=409)
    result = apply(character, kind, payload)
    if "error" in result:
        return JsonResponse(result, status=409)
    character.revision += 1
    character.save()
    GameActionReceipt.objects.create(character=character, command_id=command_id,
        generation=character.generation, digest=digest, result=result)
    return JsonResponse({"character": character_json(character), **result})


def apply(character, kind, payload):
    if kind == "quest_talk":
        if character.place != "lourizan":
            return {"error": "wrong_place"}
        if not character.beer_started:
            character.beer_started = True
            return {"pages": ["¿Me haces un recado? Hay una Birra Dreamscape en la calle de Jacobo Risa.",
                              "Guárdala en la bolsa y vuelve a hablar conmigo para entregármela. Te daré 20 monedas."]}
        item = character.items.filter(kind="birra_dreamscape", holder="bag").first()
        if not character.beer_completed and item:
            item.holder, item.slot = "consumed", None
            item.save()
            character.beer_completed, character.coins = True, character.coins + 20
            return {"pages": ["¡Esa es la birra! Gracias por el paseo. Aquí tienes tus 20 monedas."],
                    "message": "Birra entregada · +20 monedas"}
        return {"pages": []}
    if kind in ("pickup", "place"):
        item = character.items.filter(id=identifier(payload["item_id"])).first()
        if not item:
            return {"error": "item_unavailable"}
        if kind == "pickup":
            if item.holder != "world" or item.place != character.place:
                return {"error": "item_unavailable"}
            actor = payload["actor_position"]
            if not valid_position(actor, character.place) or math.dist(actor, item.position) > 2:
                return {"error": "out_of_reach"}
            slots = set(character.items.filter(holder="bag").values_list("slot", flat=True))
            free = next((index for index in range(8) if index not in slots), None)
            if free is None:
                return {"error": "bag_full"}
            item.holder, item.slot = "bag", free
        else:
            actor, position, yaw = payload["actor_position"], payload["position"], payload["yaw"]
            if (item.holder != "bag" or not valid_position(actor, character.place)
                    or not valid_position(position, character.place) or math.dist(actor, position) > 2
                    or type(yaw) is not int or yaw not in (0, 90, 180, 270)):
                return {"error": "invalid_placement"}
            item.holder, item.slot, item.place, item.position, item.yaw = "world", None, character.place, position, yaw
        item.save()
        return {"message": "Guardado en la bolsa" if kind == "pickup" else "Objeto colocado"}
    if kind in ("mount", "dismount", "respawn_mount"):
        actor = payload["actor_position"]
        if not valid_position(actor, character.place):
            return {"error": "unsafe_ground"}
        if kind == "mount":
            if character.mounted:
                return {"error": "already_mounted"}
            if character.mount_place != character.place or math.dist(actor, character.mount_position) > 2.2:
                return {"error": "out_of_reach"}
            character.mount_owned, character.mounted = True, True
        else:
            if not character.mount_owned or (kind == "dismount" and not character.mounted):
                return {"error": "mount_unavailable"}
            point = payload["position"]
            if not valid_position(point, character.place) or math.dist(actor, point) > 2:
                return {"error": "unsafe_ground"}
            character.mounted = False
        character.mount_place = character.place
        character.mount_position = actor if character.mounted else payload["position"]
        return {}
    return {"error": "unknown_action"}
