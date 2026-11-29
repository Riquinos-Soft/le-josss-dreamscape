extends RefCounted
## Validate authored reach/ground before the private transactional action API.

var authority: Node3D


func _init(owner: Node3D) -> void:
	authority = owner


func handle(peer: Dictionary, message: Dictionary) -> void:
	if peer.actor == null:
		authority.fail_peer(peer, "authentication_required")
		return
	if peer.busy or peer.leaving or peer.get("travelling", false) or peer.has("speaker"):
		error(peer, "busy")
		return
	if not peer.actor.is_on_floor():
		error(peer, "unsafe_ground")
		return
	if peer.get("action_commands", {}).has(message.get("command_id", "")):
		await replay(peer, message)
		return
	var kind: String = message.type
	var payload := {"actor_position": authority.vector_array(peer.actor.position)}
	if kind in ["pickup", "place"]:
		payload.merge(item_payload(peer, message))
	elif kind == "mount":
		var mount: Dictionary = peer.character.mount
		if mount.place != peer.character.place or not reachable(peer, vector(mount.position), 2.2):
			error(peer, "out_of_reach")
			return
	else:
		payload.position = authority.vector_array(parking_point(peer))
	if payload.has("error"):
		error(peer, payload.error)
		return
	var result := await run(peer, kind, payload, message.get("command_id"))
	if not result.has("error"):
		if not peer.has("action_commands"):
			peer.action_commands = {}
		if peer.action_commands.size() >= 64:
			peer.action_commands.erase(peer.action_commands.keys()[0])
		peer.action_commands[message.command_id] = {
			"message": message.duplicate(true), "payload": payload
		}


func replay(peer: Dictionary, message: Dictionary) -> void:
	var cached: Dictionary = peer.action_commands[message.command_id]
	if cached.message != message:
		error(peer, "command_conflict")
		return
	await run(peer, message.type, cached.payload, message.command_id)


func item_payload(peer: Dictionary, message: Dictionary) -> Dictionary:
	var item := find_item(peer, message.get("item_id"))
	if item.is_empty():
		return {"error": "item_unavailable"}
	if message.type == "pickup":
		if item.holder != "world" or item.place != peer.character.place:
			return {"error": "item_unavailable"}
		if not reachable(peer, vector(item.position), 2.0):
			return {"error": "out_of_reach"}
		return {"item_id": item.id}
	var point := vector(message.get("position"))
	var yaw: Variant = message.get("yaw")
	if not valid_placement(peer, point) or yaw not in [0.0, 90.0, 180.0, 270.0]:
		return {"error": "invalid_placement"}
	return {"item_id": item.id, "position": authority.vector_array(point), "yaw": int(yaw)}


func run(peer: Dictionary, kind: String, payload: Dictionary, command_id: Variant) -> Dictionary:
	if (
		not command_id is String
		or command_id.length() != 32
		or not command_id.is_valid_hex_number()
	):
		error(peer, "invalid_command")
		return {"error": "invalid_command"}
	peer.busy = true
	peer.progress_pending = true
	peer.actor.set_movement_intent(Vector3.ZERO)
	var result: Dictionary = await authority.call_api(
		"action",
		{
			"character_id": peer.character.id,
			"generation": peer.character.generation,
			"revision": int(peer.character.revision),
			"command_id": command_id,
			"action": kind,
			"payload": payload
		}
	)
	peer.busy = false
	peer.progress_pending = false
	if peer.failed:
		return {"error": "session_replaced"}
	if result.has("error"):
		error(peer, result.error)
		return result
	peer.character = result.character
	peer.actor.movement_speed_multiplier = 1.8 if peer.character.mount.mounted else 1.0
	authority.send(
		peer,
		{
			"type": "progress",
			"character": result.character,
			"command_id": command_id,
			"message": result.get("message", "")
		}
	)
	return result


func error(peer: Dictionary, reason: String) -> void:
	if reason in ["session_replaced", "authority_lost", "service_unavailable"]:
		authority.fail_peer(peer, reason)
	else:
		authority.send(peer, {"type": "action_error", "error": reason})


func find_item(peer: Dictionary, id: Variant) -> Dictionary:
	for item in peer.character.items:
		if item.id == id:
			return item
	return {}


func vector(value: Variant) -> Vector3:
	if not value is Array or value.size() != 3:
		return Vector3.INF
	for part in value:
		if not part is float and not part is int:
			return Vector3.INF
	return Vector3(value[0], value[1], value[2])


func reachable(peer: Dictionary, at: Vector3, reach: float) -> bool:
	if not at.is_finite() or peer.actor.position.distance_to(at) > reach:
		return false
	var origin: Vector3 = peer.actor.get_parent().to_global(at) + Vector3.UP * 0.35
	var ray := PhysicsRayQueryParameters3D.create(
		peer.actor.global_position + Vector3.UP * .9, origin, 1
	)
	return peer.actor.get_world_3d().direct_space_state.intersect_ray(ray).is_empty()


func ground(peer: Dictionary, at: Vector3) -> Vector3:
	if not at.is_finite():
		return Vector3.INF
	var parent: Node3D = peer.actor.get_parent()
	var point: Vector3 = parent.to_global(at)
	var ray := PhysicsRayQueryParameters3D.create(
		point + Vector3.UP * 1.5, point - Vector3.UP * 2, 1
	)
	var hit: Dictionary = peer.actor.get_world_3d().direct_space_state.intersect_ray(ray)
	if hit.is_empty() or hit.normal.y < .9:
		return Vector3.INF
	return parent.to_local(hit.position)


func valid_placement(peer: Dictionary, at: Vector3) -> bool:
	var supported := ground(peer, at)
	if not supported.is_finite() or absf(at.y - supported.y - .15) > .02:
		return false
	if not reachable(peer, at, 2.0):
		return false
	var shape := BoxShape3D.new()
	shape.size = Vector3(.11, .24, .11)
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.transform.origin = peer.actor.get_parent().to_global(at) + Vector3.UP * .03
	query.collision_mask = 3
	query.exclude = [peer.actor.get_rid()]
	return peer.actor.get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty()


func parking_point(peer: Dictionary) -> Vector3:
	for offset in [Vector3.RIGHT, Vector3.LEFT, Vector3.FORWARD, Vector3.BACK]:
		var point: Vector3 = ground(peer, peer.actor.position + offset * 1.25)
		if (
			point.is_finite()
			and absf(point.y - peer.actor.position.y) < .4
			and reachable(peer, point, 2)
		):
			return point
	return peer.actor.position
