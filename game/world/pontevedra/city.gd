extends Node3D
## Metric map coordinates are local to the city. Positive Z points south.

const Lantern = preload("res://world/pixel_lantern.gd")
const TreeScene = preload("res://world/vegetation/cedar.tscn")
var current_id := &"pontevedra"
var inside_salon := false
var material := ShaderMaterial.new()
var sectors := {}
var faces := PackedVector3Array()
var triangles := 2
@onready var camera_rig: Node3D = $CameraRig


func _ready() -> void:
	var data: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string("res://world/pontevedra/geometry.json")
	)
	material.shader = preload("res://world/pontevedra/stone.gdshader")
	var b: Array = data.bounds
	var corners := [
		Vector3(b[0], 0, b[1]),
		Vector3(b[2], 0, b[1]),
		Vector3(b[2], 0, b[3]),
		Vector3(b[0], 0, b[3])
	]
	var ground := batch(Vector3.ZERO)
	for i in [0, 1, 2, 0, 2, 3]:
		vertex(ground, corners[i], Vector2.ZERO, 0)
		faces.append(corners[i])
	for i in 4:
		wall_collision(corners[i], corners[(i + 1) % 4], 5)
	for surface in data.surfaces:
		horizontal(surface[1], surface[0] * 0.012, surface[0])
	for building in data.buildings:
		var height: float = building[1]
		horizontal(building[4], height, 4)
		for ring in building[3]:
			for i in range(1, ring.size()):
				var a := point(ring[i - 1])
				var end := point(ring[i])
				if a.distance_to(end) < 0.001:
					continue
				wall_collision(a, end, height)
				facade(a, end, height, building[2])
	var shape := ConcavePolygonShape3D.new()
	shape.backface_collision = true
	shape.set_faces(faces)
	var body := StaticBody3D.new()
	var collider := CollisionShape3D.new()
	collider.shape = shape
	body.add_child(collider)
	add_child(body)
	faces.clear()
	for surface in sectors.values():
		var mesh := MeshInstance3D.new()
		mesh.mesh = surface.commit()
		mesh.material_override = material
		add_child(mesh)
	sectors.clear()
	for tree in data.trees:
		var plant := TreeScene.instantiate()
		plant.tracked_player = $Player
		plant.position = point(tree)
		add_child(plant)
	for pos in data.lamps + [[-47, 104], [-56, 93], [-55, 37], [-41, 14], [11, -103], [-28, -110]]:
		var light := Lantern.new()
		light.place_id = current_id
		light.position = point(pos)
		add_child(light)
	var touch := preload("res://v2/characters/local_input.gd").new()
	touch.name = "Movement"
	touch.actor = $Player
	touch.camera = $CameraRig/Camera
	$Credits.add_child(touch)
	touch.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _process(_delta: float) -> void:
	material.set_shader_parameter("focus", $Player.position)


func point(pair: Array) -> Vector3:
	return Vector3(pair[0], 0, pair[1])


func batch(at: Vector3) -> SurfaceTool:
	var key := Vector2i(floori(at.x / 48), floori(at.z / 48))
	if not sectors.has(key):
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		sectors[key] = surface
	return sectors[key]


func vertex(surface: SurfaceTool, at: Vector3, uv: Vector2, kind: int, shade := 1.0) -> void:
	surface.set_uv(uv)
	surface.set_uv2(Vector2(kind, shade))
	surface.add_vertex(at)


func horizontal(coords: Array, height: float, kind: int) -> void:
	for i in range(0, coords.size(), 3):
		var surface := batch(point(coords[i]))
		for j in 3:
			vertex(surface, point(coords[i + j]) + Vector3.UP * height, Vector2.ZERO, kind)
		triangles += 1


func wall_collision(a: Vector3, b: Vector3, height: float) -> void:
	var up := Vector3.UP * height
	faces.append_array(PackedVector3Array([a, b, b + up, a, b + up, a + up]))


func facade(a: Vector3, b: Vector3, height: float, style: int) -> void:
	var surface := batch(a)
	var width := a.distance_to(b)
	var shade := .72 + .28 * absf((b - a).normalized().dot(Vector3(.85, 0, .53)))
	var repeats := maxf(1, roundf(width / 2.95))
	for corner in [
		Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector2.ZERO, Vector2.ONE, Vector2.DOWN
	]:
		var pos: Vector3 = a.lerp(b, corner.x) + Vector3.UP * height * corner.y
		var uv := Vector2(corner.x * repeats, corner.y * height)
		vertex(surface, pos, uv, 5 + style if width > 1.65 else 10, shade)
	triangles += 2
