extends SceneTree
## Existing mission/bag/chicken composition driven by acknowledged account state.

const Catalog = preload("res://v2/characters/appearance_catalog.gd")
const Actor = preload("res://v2/characters/actor.gd")
var session: Node3D
var failures := 0
var checks := 0
var character := {
	"id": "fixture",
	"appearance": Catalog.preset(),
	"position": [9.6, .05, 0],
	"saved_at": "2026-10-19T12:00:00Z",
	"place": "lourizan",
	"coins": 0,
	"quest": {"started": false, "completed": false},
	"mount":
	{"owned": false, "mounted": false, "place": "street", "position": [-9.86, .5454, 42.05]},
	"items":
	[
		{
			"id": "beer",
			"kind": "birra_dreamscape",
			"holder": "world",
			"slot": null,
			"place": "street",
			"position": [5.5, 2.4436, .8],
			"yaw": 0
		}
	]
}


func _initialize() -> void:
	call_deferred("run")


func run() -> void:
	session = load("res://v2/account/session.tscn").instantiate()
	root.add_child(session)
	current_scene = session
	session.get_node("Daylight").preview_hour = 13.0
	session.handle_packet({"type": "welcome", "character": character})
	var view: Node3D = session.progress_view
	await frames(3)
	check(view.inventory.occupied_count() == 0, "new bag is empty")
	check(not view.chicken.visible, "unacquired chicken remains in the street")
	character.quest.started = true
	update_state()
	check(
		view.bag.errand_status.text.contains("Lleva la birra"),
		"original mission objective is restored"
	)
	travel("street", [5.2, 2.3, .8])
	await frames(5)
	check(view.world_items.size() == 1, "original bottle appears in its authored street spot")
	check(view.near_item == "beer", "nearby personal beer is pickable")
	character.items[0].holder = "bag"
	character.items[0].slot = 0
	update_state()
	check(view.world_items.is_empty(), "acknowledged pickup removes world representation")
	check(view.inventory.occupied_count() == 1, "acknowledged pickup fills one bag slot")
	view.open_bag()
	check(
		view.bag.is_open and not session.input_adapter.is_physics_processing(),
		"bag owns modal input"
	)
	await capture("mission-bag")
	view.start_placement(0)
	check(
		view.preview != null and view.placing == "beer",
		"original bottle placement preview restored"
	)
	view.confirm_placement()
	check(
		view.pending and view.inventory.occupied_count() == 1,
		"placement waits for durable acknowledgement"
	)
	view.handle({"type": "action_error", "error": "invalid_placement"})
	check(
		view.inventory.occupied_count() == 1 and view.placing == "beer",
		"rejected placement keeps item and preview"
	)
	view.cancel_placement()
	character.items[0].holder = "consumed"
	character.items[0].slot = null
	character.quest.completed = true
	character.coins = 20
	update_state()
	check(view.inventory.occupied_count() == 0, "delivery consumes the actual bag item")
	check(view.bag.errand_status.text.contains("20 monedas"), "original reward is shown in bag")
	travel("street", [-8.6, .55, 42.05])
	await frames(6)
	check(view.chicken.visible and view.can_mount(), "original street chicken is reachable")
	await capture("chicken-parked")
	character.mount.owned = true
	character.mount.mounted = true
	character.mount.position = [-8.6, .55, 42.05]
	update_state()
	session.facing = &"down"
	session.presenter.play(&"idle_down")
	await frames(4)
	check(session.presenter.riding, "canonical rider keeps its mounted state")
	check(session.presenter.position.y > 1.8, "original saddle lift is preserved")
	check(
		is_equal_approx(view.chicken.sprite.pixel_size, .04),
		"original chicken pixel scale preserved"
	)
	await capture("chicken-rider")
	character.mount.mounted = false
	character.mount.position = [-9.86, .5454, 42.05]
	update_state()
	await frames(3)
	check(
		not session.presenter.riding and is_equal_approx(session.presenter.position.y, 1.05),
		"dismount restores canonical stance"
	)
	session.connection_error("connection_lost")
	check(
		not view.bag.is_open and not view.pending and view.preview == null,
		"disconnect clears modal/placement state"
	)
	await check_speed()
	print("Account progress: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


func update_state() -> void:
	session.handle_packet({"type": "progress", "character": character, "message": ""})


func travel(place: String, position: Array) -> void:
	character.place = place
	character.position = position
	session.handle_packet(
		{"type": "travelled", "place": place, "position": position, "character": character}
	)


func check_speed() -> void:
	var one := Actor.new()
	var two := Actor.new()
	one.position = Vector3(15, 0, 0)
	two.position = Vector3(15, 0, 3)
	root.add_child(one)
	root.add_child(two)
	one.collision_mask = 0
	two.collision_mask = 0
	two.movement_speed_multiplier = 1.8
	one.set_movement_intent(Vector3.RIGHT)
	two.set_movement_intent(Vector3.RIGHT)
	await frames(12)
	check(
		is_equal_approx((two.position.x - 15) / (one.position.x - 15), 1.8),
		"mounted physics is exactly base x1.8"
	)
	one.queue_free()
	two.queue_free()


func frames(count: int) -> void:
	for _frame in range(count):
		await physics_frame
	await process_frame


func capture(label: String) -> void:
	if DisplayServer.get_name() == "headless" or "--capture" not in OS.get_cmdline_user_args():
		return
	await RenderingServer.frame_post_draw
	var folder := ProjectSettings.globalize_path("res://../build/verification/progress")
	DirAccess.make_dir_recursive_absolute(folder)
	root.get_texture().get_image().save_png(folder.path_join(label + ".png"))


func check(passed: bool, label: String) -> void:
	checks += 1
	if not passed:
		failures += 1
		push_error(label)
