extends Node3D
## Existing bag, bottle and chicken art; all durable changes require server ack.

const Inventory = preload("res://inventory/inventory.gd")
const Item = preload("res://items/item_instance.gd")
const Definition = preload("res://items/item_definition.gd")
const WorldItem = preload("res://items/world_item.gd")
const Chicken = preload("res://v2/account/chicken_visual.gd")
var session: Node3D
var state := {}
var bag: CanvasLayer
var inventory := Inventory.new()
var instances := {}
var world_items := {}
var chicken: Node3D
var pickup_button: Button
var mount_button: Button
var confirm_button: Button
var cancel_button: Button
var pending := false
var placing := ""
var target := Vector3.INF
var yaw := 0
var preview: MeshInstance3D
var near_item := ""


func _ready() -> void:
	bag = preload("res://inventory/bag_ui.tscn").instantiate()
	add_child(bag)
	bag.bind_inventory(inventory)
	bag.open_requested.connect(open_bag)
	bag.close_requested.connect(close_bag)
	bag.slot_selected.connect(start_placement)
	pickup_button = button("E · Guardar birra", pickup)
	mount_button = button("F · Montar gallina", toggle_mount)
	confirm_button = button("Colocar aquí", confirm_placement)
	cancel_button = button("Cancelar", cancel_placement)
	bag.open_button.hide()


func button(text: String, callback: Callable) -> Button:
	var control := Button.new()
	control.text = text
	control.custom_minimum_size.y = 48
	control.pressed.connect(callback)
	control.hide()
	session.world_view.actions.add_child(control)
	return control


func is_modal() -> bool:
	return bag.is_open or placing != "" or pending


func available() -> bool:
	return (
		session.admitted
		and not session.world_view.pending
		and not session.world_view.map_ui.is_open
		and not session.world_view.dialogue.is_open
	)


func apply_state(character: Dictionary) -> void:
	state = character
	if not state.has("items"):
		return
	for node in world_items.values():
		node.queue_free()
	world_items.clear()
	var slots: Array[Item] = []
	slots.resize(8)
	for data in state.items:
		if not instances.has(data.id):
			instances[data.id] = Item.new(instances.size() + 1, Definition.new())
		var item: Item = instances[data.id]
		if data.holder == "bag":
			slots[int(data.slot)] = item
		elif data.holder == "world" and data.place == String(session.current_id):
			var node := WorldItem.new(item)
			add_child(node)
			node.position = session.to_vector(data.position)
			node.rotation.y = deg_to_rad(float(data.yaw))
			world_items[data.id] = node
	inventory.restore_slots(slots)
	bag.set_errand_status(int(state.coins), state.quest.started, state.quest.completed)
	if session.presenter != null:
		session.presenter.riding = state.mount.mounted
	if chicken == null and session.presenter != null:
		chicken = Chicken.new()
		chicken.actor = session.actor
		chicken.rider = session.presenter
		chicken.camera = session.camera
		add_child(chicken)


func handle(message: Dictionary) -> void:
	pending = false
	if message.type == "progress":
		cancel_placement()
		apply_state(message.character)
		bag.show_feedback(message.get("message", ""))
		session.world_view.feedback.text = message.get("message", "")
		session.notify_parent({"type": "saved", "saved_at": message.character.saved_at})
	else:
		session.world_view.feedback.text = "Acércate al objeto o busca suelo libre e inténtalo otra vez."
	session.world_view.refresh_controls()


func _process(_delta: float) -> void:
	var active := available()
	bag.open_button.visible = active and not is_modal()
	near_item = ""
	for id in world_items:
		if session.actor.position.distance_to(world_items[id].position) <= 2:
			near_item = id
	pickup_button.visible = active and not is_modal() and near_item != ""
	mount_button.visible = active and not is_modal() and can_mount()
	mount_button.text = (
		"F · Bajar" if state.get("mount", {}).get("mounted", false) else "F · Montar gallina"
	)
	confirm_button.visible = active and placing != "" and not pending
	confirm_button.disabled = not target.is_finite()
	cancel_button.visible = active and placing != "" and not pending
	if preview != null:
		preview.visible = target.is_finite()
		if preview.visible:
			preview.position = target
			preview.rotation.y = deg_to_rad(yaw)
	if chicken != null:
		var mount: Dictionary = state.mount
		chicken.present(
			session.admitted and mount.place == String(session.current_id),
			mount.mounted,
			session.to_vector(mount.position),
			session.facing,
			(
				String(session.presenter.animation).begins_with("walk_")
				or (
					mount.mounted
					and session.actor.position.distance_to(session.target_position) > .03
				)
			)
		)


func can_mount() -> bool:
	if not state.has("mount") or state.mount.place != String(session.current_id):
		return false
	return (
		state.mount.mounted
		or session.actor.position.distance_to(session.to_vector(state.mount.position)) <= 2.2
	)


func open_bag() -> void:
	if not available() or is_modal():
		return
	bag.open_bag()
	session.world_view.refresh_controls()


func close_bag() -> void:
	bag.close_bag()
	session.world_view.refresh_controls()


func send_action(kind: String, payload := {}) -> void:
	if pending or not available():
		return
	pending = true
	payload.type = kind
	payload.command_id = session.command_id()
	session.send(payload)
	session.world_view.refresh_controls()


func pickup() -> void:
	if near_item != "" and not is_modal():
		send_action("pickup", {"item_id": near_item})


func toggle_mount() -> void:
	if can_mount() and not is_modal():
		send_action("dismount" if state.mount.mounted else "mount")


func start_placement(slot: int) -> void:
	for item in state.get("items", []):
		if item.holder == "bag" and int(item.slot) == slot:
			placing = item.id
			bag.close_bag()
			yaw = 0
			preview = WorldItem.make_visual(Definition.new(), Color(.3, .9, .65))
			add_child(preview)
			var forward: Vector3 = -session.camera.global_basis.z
			forward.y = 0
			target = supported(session.actor.position + forward.normalized() * 1.1)
			session.world_view.refresh_controls()
			return


func supported(point: Vector3) -> Vector3:
	var query := PhysicsRayQueryParameters3D.create(
		point + Vector3.UP * 1.5, point - Vector3.UP * 2, 1
	)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty() or hit.normal.y < .9:
		return Vector3.INF
	var at: Vector3 = hit.position + Vector3.UP * .15
	return at if session.actor.position.distance_to(at) <= 2 else Vector3.INF


func confirm_placement() -> void:
	if placing != "" and target.is_finite():
		send_action(
			"place", {"item_id": placing, "position": [target.x, target.y, target.z], "yaw": yaw}
		)


func cancel_placement() -> void:
	placing = ""
	if preview != null:
		preview.queue_free()
		preview = null
	session.world_view.refresh_controls()


func reset_ui() -> void:
	pending = false
	bag.close_bag()
	cancel_placement()
	if chicken != null:
		chicken.hide()


func _unhandled_input(event: InputEvent) -> void:
	if placing != "":
		placement_input(event)
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_B, KEY_P:
				open_bag()
			KEY_F:
				toggle_mount()
			KEY_E:
				if near_item == "" or not available():
					return
				pickup()
			_:
				return
		get_viewport().set_input_as_handled()


func placement_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_ESCAPE:
				cancel_placement()
			KEY_Q:
				yaw = posmod(yaw - 90, 360)
			KEY_E:
				yaw = posmod(yaw + 90, 360)
		get_viewport().set_input_as_handled()
	elif (
		event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	):
		confirm_placement()
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion or (event is InputEventScreenTouch and event.pressed):
		var origin: Vector3 = session.camera.project_ray_origin(event.position)
		var ray := PhysicsRayQueryParameters3D.create(
			origin, origin + session.camera.project_ray_normal(event.position) * 200, 1
		)
		var hit := get_world_3d().direct_space_state.intersect_ray(ray)
		target = supported(hit.position) if not hit.is_empty() else Vector3.INF
