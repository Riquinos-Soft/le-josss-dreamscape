extends Node3D
## Hand-authored silhouettes. Anchors are from the ODbL feature index.

const GRANITE := Color("958774")
const TRIM := Color("c6b598")
const WATER := Color("549592")
const BRONZE := Color("37615a")


func _ready() -> void:
	var cross := landmark("Cruceiro", Vector3(18.622, 0, -100.107), .84)
	for i in 3:
		block(cross, .1 + .2 * i, 1.65 - i * .32, .2, GRANITE)
	round_piece(cross, 1.9, .18, 2.6, TRIM)
	block(cross, 3.2, .62, .22, GRANITE)
	block(cross, 3.94, .18, 1.4, TRIM)
	var arm := block(cross, 4.1, 1.02, .16, TRIM)
	arm.scale.z = .17
	fountain("Ferraria", Vector3(-14.55, 0, 49.56), 3.8, GRANITE)
	fountain("Verdura", Vector3(-19.65, 0, -123.845), 1.25, BRONZE)


func landmark(label: String, at: Vector3, radius: float) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = label
	body.position = at
	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = 2
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position.y = 1
	body.add_child(collision)
	add_child(body)
	return body


func fountain(label: String, at: Vector3, radius: float, stone: Color) -> void:
	var body := landmark(label, at, radius)
	round_piece(body, .22, radius, .44, stone)
	round_piece(body, .45, radius - .16, .04, WATER)
	round_piece(body, 1.55, .18, 2.3, stone)
	for i in 2:
		var y := 1.24 + i * .94
		var r := radius * .47 / (i + 1)
		round_piece(body, y, r, .20, stone)
		round_piece(body, y + .12, r - .08, .05, WATER)
	round_piece(body, 2.75, .28, .32, TRIM)


func round_piece(body: Node3D, y: float, r: float, h: float, color: Color) -> void:
	var mesh := CylinderMesh.new()
	mesh.radial_segments = 12
	mesh.rings = 0
	mesh.top_radius = r
	mesh.bottom_radius = r
	mesh.height = h
	put(body, y, mesh, color)


func block(body: Node3D, y: float, w: float, h: float, color: Color) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = Vector3(w, h, w)
	return put(body, y, mesh, color)


func put(body: Node3D, y: float, mesh: Mesh, color: Color) -> MeshInstance3D:
	var piece := MeshInstance3D.new()
	piece.mesh = mesh
	piece.position.y = y
	var paint := StandardMaterial3D.new()
	paint.albedo_color = color
	piece.material_override = paint
	body.add_child(piece)
	return piece
