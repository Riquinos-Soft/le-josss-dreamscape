import json
import uuid

from django.conf import settings
from django.test import TestCase

from .catalog import DEFAULT
from .models import Account, Character, CharacterItem


class ProgressTests(TestCase):
    def setUp(self):
        Account.objects.create_user("test@example.invalid", "test")
        self.client.post("/", {"email": "test", "password": "test"})
        self.client.post("/character/create/", {"name": "Viajero", **DEFAULT})
        self.epoch = self.private("start", {}).json()["epoch"]
        self.character = self.join()
        self.sequence = 0

    def private(self, kind, data):
        return self.client.post("/internal/" + kind + "/", json.dumps({"epoch": getattr(self, "epoch", ""), **data}),
            content_type="application/json", HTTP_AUTHORIZATION="Bearer " + settings.AUTHORITY_SECRET)

    def join(self):
        ticket = self.client.post("/api/ticket/").json()["ticket"]
        return self.private("consume", {"ticket": ticket}).json()

    def action(self, kind, payload=None, command_id=None, **overrides):
        data = {"character_id": self.character["id"], "generation": self.character["generation"],
                "revision": Character.objects.get(pk=self.character["id"]).revision,
                "command_id": command_id or str(uuid.uuid4()), "action": kind, "payload": payload or {}}
        return self.private("action", {**data, **overrides})

    def arrive(self, place, position, carry=False):
        self.sequence += 1
        response = self.private("checkpoint", {"character_id": self.character["id"],
            "generation": self.character["generation"], "sequence": self.sequence,
            "place": place, "position": position, "carry_mount": carry})
        self.assertEqual(response.status_code, 200)
        return response.json()

    def test_offer_pickup_place_delivery_and_replay_are_durable_once(self):
        beer = self.character["items"][0]
        offer = str(uuid.uuid4())
        response = self.action("quest_talk", {"coins": 999}, offer)
        self.assertTrue(response.json()["character"]["quest"]["started"])
        self.assertEqual(response.json()["character"]["coins"], 0)
        self.arrive("street", [5.5, 1.8, .8])
        payload = {"item_id": beer["id"], "actor_position": [5.5, 1.8, .8]}
        pickup = str(uuid.uuid4())
        self.assertEqual(self.action("pickup", payload, pickup).json()["character"]["items"][0]["holder"], "bag")
        self.assertEqual(self.action("pickup", payload, pickup).status_code, 200)
        self.assertEqual(CharacterItem.objects.count(), 1)
        self.assertEqual(self.action("pickup", payload).status_code, 409)
        placement = {**payload, "position": [5.8, 1.8, .8], "yaw": 90}
        self.assertEqual(self.action("place", placement).status_code, 200)
        self.assertEqual(self.action("pickup", payload).status_code, 200)
        self.arrive("lourizan", [9.6, .05, 0])
        deliver = str(uuid.uuid4())
        result = self.action("quest_talk", command_id=deliver).json()["character"]
        self.assertEqual(result["coins"], 20)
        self.assertTrue(result["quest"]["completed"])
        self.assertEqual(result["items"][0]["holder"], "consumed")
        self.assertEqual(self.action("quest_talk", command_id=deliver).json()["character"]["coins"], 20)
        self.assertEqual(self.action("quest_talk").json()["character"]["coins"], 20)
        restored = self.join()
        self.assertEqual(restored["items"][0]["id"], beer["id"])
        self.assertEqual(restored["coins"], 20)
        self.assertTrue(restored["quest"]["completed"])

    def test_ownership_capacity_and_payload_replay_are_validated(self):
        beer = self.character["items"][0]
        self.arrive("street", [5.5, 1.8, .8])
        other = Account.objects.create_user("other@example.invalid", "unrelated-password")
        owner = Character.objects.create(account=other, name="Otro", appearance=DEFAULT, position=[9.6, .05, 0])
        foreign = CharacterItem.objects.create(character=owner, position=[5.5, 1.8, .8])
        payload = {"item_id": str(foreign.id), "actor_position": [5.5, 1.8, .8]}
        self.assertEqual(self.action("pickup", payload).json()["error"], "item_unavailable")
        for slot in range(8):
            CharacterItem.objects.create(character_id=self.character["id"], spawn_key=f"fixture-{slot}", holder="bag", slot=slot)
        payload["item_id"] = beer["id"]
        self.assertEqual(self.action("pickup", payload).json()["error"], "bag_full")
        CharacterItem.objects.filter(character_id=self.character["id"], spawn_key__startswith="fixture-").delete()
        command = str(uuid.uuid4())
        self.assertEqual(self.action("pickup", payload, command).status_code, 200)
        self.assertEqual(self.action("pickup", {**payload, "actor_position": [6, 1.8, .8]}, command).json()["error"], "command_conflict")

    def test_mount_travel_dismount_resume_and_unsafe_ground(self):
        home = [-9.86, .435, 42.05]
        self.assertEqual(self.action("mount", {"actor_position": [9.6, .05, 0]}).status_code, 409)
        self.arrive("street", home)
        mounted = self.action("mount", {"actor_position": home}).json()["character"]
        self.assertTrue(mounted["mount"]["mounted"])
        arrival = self.arrive("lourizan", [9.6, .05, 0], carry=True)
        self.assertEqual(arrival["mount"]["place"], "lourizan")
        self.assertEqual(arrival["mount"]["position"], arrival["position"])
        self.assertTrue(self.join()["mount"]["mounted"])
        self.character = self.private("consume", {"ticket": self.client.post("/api/ticket/").json()["ticket"]}).json()
        bad = {"actor_position": [9.6, .05, 0], "position": [900, 0, 0]}
        self.assertEqual(self.action("dismount", bad).status_code, 409)
        self.assertTrue(Character.objects.get(pk=self.character["id"]).mounted)
        good = {**bad, "position": [10.6, .05, 0]}
        self.assertFalse(self.action("dismount", good).json()["character"]["mount"]["mounted"])
        self.assertEqual(self.action("dismount", good).json()["error"], "mount_unavailable")
        restored = self.join()["mount"]
        self.assertTrue(restored["owned"])
        self.assertEqual(restored["position"], good["position"])

    def test_stale_session_revision_lease_and_malformed_command_cannot_mutate(self):
        self.assertEqual(self.action("quest_talk", revision=-1).json()["error"], "stale_state")
        self.assertEqual(self.action("quest_talk", command_id=123).status_code, 400)
        previous = self.character
        self.character = self.join()
        self.assertEqual(self.action("quest_talk", generation=previous["generation"]).json()["error"], "session_replaced")
        self.private("start", {})
        self.assertEqual(self.action("quest_talk").json()["error"], "authority_lost")
        saved = Character.objects.get(pk=previous["id"])
        self.assertFalse(saved.beer_started)
        self.assertEqual(saved.coins, 0)
