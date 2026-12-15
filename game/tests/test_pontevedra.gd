extends SceneTree

var city: Node3D
var actor: CharacterBody3D
var failures := 0
var capture := false


func _initialize() -> void:
	call_deferred("run")


func run() -> void:
	capture = "--capture" in OS.get_cmdline_user_args()
	var start := Time.get_ticks_usec()
	city = load("res://world/pontevedra/pontevedra.tscn").instantiate()
	root.add_child(city)
	current_scene = city
	print("City load ms ", (Time.get_ticks_usec() - start) / 1000.0, " triangles ", city.triangles)
	actor = city.get_node("Player")
	var daylight := city.get_node("Daylight")
	daylight.preview_hour = 13
	for i in 30:
		await physics_frame
	check(actor.is_on_floor() and actor.position.distance_to(Vector3(-43, 0, 107)) < .1, "spawn")
	check(actor.test_move(actor.global_transform, Vector3(50, 0, 0)), "chapel collision")
	check(
		actor.test_move(Transform3D(Basis.IDENTITY, Vector3(0, .05, 249)), Vector3(0, 0, 3)),
		"boundary"
	)
	await shot("peregrina")
	city.get_node("Credits/Movement").set_physics_process(false)
	var points := [
		Vector2(-60, 96),
		Vector2(-51, 34),
		Vector2(-20, 54),
		Vector2(-51, 34),
		Vector2(-37, -25),
		Vector2(-32, -33),
		Vector2(-2, -89),
		Vector2(6, -100),
		Vector2(16, -98),
		Vector2(11, -111),
		Vector2(14, -124),
		Vector2(-11, -126),
		Vector2(-23, -120)
	]
	var labels := {2: "ferraria", 5: "rua", 8: "lena", 12: "verdura"}
	for index in points.size():
		var target := Vector3(points[index].x, 0, points[index].y)
		for tick in 1500:
			var delta := target - actor.position
			delta.y = 0
			if delta.length() < .09:
				break
			actor.set_movement_intent(delta.normalized())
			await physics_frame
			if not actor.is_on_floor():
				check(false, "lost floor")
				break
		actor.set_movement_intent(Vector3.ZERO)
		check(actor.position.distance_to(target) < .2, "route %s at %s" % [target, actor.position])
		if failures:
			break
		if labels.has(index):
			if index == 12:
				daylight.preview_hour = 20
			await shot(labels[index])
	if capture:
		daylight.preview_hour = 13
		city.material.set_shader_parameter("overview", true)
		var overhead := Camera3D.new()
		overhead.projection = Camera3D.PROJECTION_ORTHOGONAL
		overhead.size = 525
		overhead.far = 700
		overhead.position.y = 400
		overhead.rotation_degrees.x = -90
		city.add_child(overhead)
		overhead.make_current()
		await shot("overview")
	print("Pontevedra: ", failures, " failures")
	quit(1 if failures else 0)


func shot(label: String) -> void:
	for i in 40:
		await physics_frame
	check(city.camera_rig.position.distance_to(actor.position + Vector3.UP * .9) < .1, "follow")
	if not capture:
		return
	var started := Time.get_ticks_usec()
	for i in 40:
		await RenderingServer.frame_post_draw
	print(
		label,
		" fps ",
		40000000.0 / (Time.get_ticks_usec() - started),
		" draws ",
		Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
		" primitives ",
		Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),
		" memory ",
		Performance.get_monitor(Performance.MEMORY_STATIC)
	)
	var folder := ProjectSettings.globalize_path("res://../docs/images/m01/")
	DirAccess.make_dir_recursive_absolute(folder)
	check(root.get_texture().get_image().save_png(folder + label + ".png") == OK, "capture")


func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error(label)
