extends Node3D
## Authored facade and forecourt from photographic reference, batched by material.

@export var place_scale := 1.2
var architecture: Node3D
var batches: Dictionary = {}
var ornament_materials: Dictionary = {}
var stone: ShaderMaterial
var trim: ShaderMaterial
var shadow: ShaderMaterial
var slate: ShaderMaterial
var glass: ShaderMaterial
var frame: ShaderMaterial
var reflection: ShaderMaterial
var green: ShaderMaterial
var leaf: ShaderMaterial
var bloom: ShaderMaterial
var plaster: ShaderMaterial
var gold: ShaderMaterial


func _ready() -> void:
	architecture = Node3D.new()
	architecture.name = "Architecture"
	architecture.scale = Vector3.ONE * place_scale
	add_child(architecture)
	stone = paint(Color("b7ad98"), 1)
	trim = paint(Color("ded3b9"))
	plaster = paint(Color("c4a89b"))
	gold = paint(Color("ac9257"))
	shadow = paint(Color("68685f"), 1)
	slate = paint(Color("354555"), 2)
	glass = paint(Color("263f46"))
	frame = paint(Color("c9d4c4"))
	reflection = paint(Color("75918a"))
	green = paint(Color("263f32"))
	leaf = paint(Color("526c42"))
	bloom = paint(Color("bb7181"))
	build_palace()
	build_gallery_details()
	build_stairs()
	build_garden()
	build_garden_furniture()
	if has_node("Exit/Marker"):
		$Exit/Marker.hide()
		paving_compass(Vector3($Exit.position.x, 0.055, $Exit.position.z))
	for material in batches:
		var visual := MeshInstance3D.new()
		visual.mesh = batches[material].commit()
		visual.material_override = material
		architecture.add_child(visual)
	for marker in ["Arrival", "Exit", "Player"]:
		if has_node(marker):
			get_node(marker).position *= place_scale
	if has_node("Player"):
		$Player.spawn_transform = $Player.transform
		$CameraRig.base_orthographic_size = 13.5
		$CameraRig/Camera.projection = Camera3D.PROJECTION_ORTHOGONAL
		$CameraRig.focus_height = 0.9
		$CameraRig.snap_to_target()


func paint(color: Color, pattern: int = 0) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = preload("res://world/lourizan_architecture.gdshader")
	material.set_shader_parameter("paint", color)
	material.set_shader_parameter("pattern", pattern)
	return material


func piece(mesh: Mesh, position: Vector3, material: Material, rotation := Vector3.ZERO) -> void:
	if not batches.has(material):
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		batches[material] = surface
	batches[material].append_from(mesh, 0, Transform3D(Basis.from_euler(rotation), position))


func box(position: Vector3, size: Vector3, material: Material, solid := false) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	piece(mesh, position, material)
	if solid:
		var shape := BoxShape3D.new()
		shape.size = size
		collision(position, shape)


func collision(
	position: Vector3, shape: Shape3D, rotation := Vector3.ZERO, body: StaticBody3D = null
) -> void:
	if body == null:
		body = StaticBody3D.new()
		architecture.add_child(body)
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position = position
	collider.rotation = rotation
	body.add_child(collider)


func column(position: Vector3, radius: float, height: float, material: Material) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius * 0.88
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 8
	piece(mesh, position, material)


func roof(center: Vector3, width: float, depth: float, rise := 2.4) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var corners: Array[Vector3] = []
	for level in [0.0, rise]:
		var inset := 0.0 if level == 0 else 1.2
		for point in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			corners.append(
				Vector3(point.x * (depth / 2 - inset), level, point.y * (width / 2 - inset))
			)
	for side in 4:
		var next := (side + 1) % 4
		for index in [side, side + 4, next, next, side + 4, next + 4]:
			surface.add_vertex(corners[index])
	surface.generate_normals()
	surface.index()
	piece(surface.commit(), center, slate)
	box(center + Vector3.UP * rise, Vector3(depth - 2.2, 0.15, width - 2.2), slate)
	box(center, Vector3(depth + 0.25, 0.22, width + 0.25), trim)


func ornament(at: Vector3, size: Vector2, asset: String, turn := 0.0) -> void:
	if not ornament_materials.has(asset):
		var material := StandardMaterial3D.new()
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		material.alpha_scissor_threshold = 0.5
		material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		material.cull_mode = BaseMaterial3D.CULL_DISABLED
		material.albedo_texture = load("res://assets/art/architecture/lourizan-" + asset + ".svg")
		ornament_materials[asset] = material
	var mesh := QuadMesh.new()
	mesh.size = size
	piece(mesh, at, ornament_materials[asset], Vector3(0, PI / 2 + turn, 0))


func carved_post(at: Vector3, height := 0.86) -> void:
	# Drawn relief faces the fixed isometric camera without intersecting cutout planes.
	ornament(at + Vector3.UP * height / 2, Vector2(0.35, height), "baluster", -PI / 4)


func window(at: Vector3, width := 1.25, height := 2.6) -> void:
	ornament(at + Vector3(0.21, 0, 0), Vector2(width + 0.28, height + 0.32), "window")
	box(at + Vector3(0.10, -height / 2 - 0.16, 0), Vector3(0.28, 0.13, width + 0.32), trim)


func balustrade(start: Vector3, end: Vector3) -> void:
	var length := start.distance_to(end)
	var along_z := absf(end.z - start.z) > absf(end.x - start.x)
	var size := Vector3(0.27, 0.16, length) if along_z else Vector3(length, 0.16, 0.27)
	box((start + end) / 2 + Vector3.UP * 0.9, size, trim)
	box((start + end) / 2, size, shadow)
	for index in range(ceili(length / 0.45) + 1):
		var base := start.lerp(end, float(index) / ceili(length / 0.45))
		carved_post(base)


func build_palace() -> void:
	box(Vector3(-8, 4.55, 0), Vector3(10, 9.1, 38), plaster, true)
	roof(Vector3(-8, 9.14, 0), 38.0, 10.0, 1.25)
	for y in [0.3, 3.65, 4.0, 8.75, 9.15]:
		box(Vector3(-2.85, y, 0), Vector3(0.55, 0.22, 38.4), trim)
	for z in range(-36, 37):
		box(Vector3(-2.73, 8.92, z * 0.51), Vector3(0.37, 0.24, 0.18), stone)
	for z in range(-17, 18, 2):
		window(Vector3(-2.84, 6.45, z), 1.45, 3.55)
		box(Vector3(-2.64, 6.35, z + 0.95), Vector3(0.32, 4.65, 0.25), trim)
	# The two raised glazed pavilions and their steep slate mansards.
	for z in [-10.0, 10.0]:
		box(Vector3(-6.25, 10.3, z), Vector3(7.3, 3.5, 6.5), stone)
		for offset in [-2.1, 0.0, 2.1]:
			window(Vector3(-2.55, 10.35, z + offset), 1.65, 2.7)
		roof(Vector3(-6.25, 12.15, z), 6.9, 7.7)
		column(Vector3(-6.25, 15.1, z), 0.09, 1.1, trim)
		ornament(Vector3(-1.84, 13.0, z), Vector2(1.55, 1.55), "dormer")
	# Central clock pavilion, pilasters, upper balcony and entry.
	box(Vector3(-5.6, 9.8, 0), Vector3(6.8, 2.5, 6.2), stone)
	# A higher central mansard anchors the skyline between the two wing roofs.
	box(Vector3(-5.6, 11.65, 0), Vector3(6.8, 1.8, 6.2), stone)
	roof(Vector3(-5.6, 12.65, 0), 6.6, 7.2)
	column(Vector3(-5.6, 15.55, 0), 0.12, 0.9, shadow)
	for y in [10.7, 11.14, 12.44]:
		box(Vector3(-2.12, y, 0), Vector3(0.72, 0.20, 6.5), trim)
	for z in [-2.65, 2.65]:
		box(Vector3(-1.95, 11.70, z), Vector3(0.48, 1.24, 0.44), trim)
		ornament(Vector3(-1.64, 11.78, z), Vector2(0.40, 1.10), "baluster")
	box(Vector3(-2.0, 13.35, 0), Vector3(0.65, 1.95, 1.92), stone)
	ornament(Vector3(-1.60, 13.49, 0), Vector2(2.45, 2.45), "clock")
	window(Vector3(-2.05, 6.45, 0), 2.05, 3.0)
	# Glazed fanlight and its cut-stone surround below the clock.
	var spring := Vector3(-1.76, 7.92, 0)
	var fan := SurfaceTool.new()
	fan.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 11:
		var angle := PI * (i + 0.5) / 11
		fan.add_vertex(Vector3.ZERO)
		for edge in [i, i + 1]:
			var a: float = PI * edge / 11
			fan.add_vertex(Vector3(0, sin(a), cos(a)) * 1.13)
		var stone_block := BoxMesh.new()
		stone_block.size = Vector3(0.21, 0.26, 0.40)
		piece(
			stone_block,
			spring + Vector3(0, sin(angle), cos(angle)) * 1.13,
			trim,
			Vector3(PI / 2 - angle, 0, 0)
		)
	for i in range(1, 6):
		var angle := PI * i / 6
		var glazing_bar := BoxMesh.new()
		glazing_bar.size = Vector3(0.08, 1.0, 0.055)
		piece(
			glazing_bar,
			spring + Vector3(0, sin(angle), cos(angle)) * 0.5,
			frame,
			Vector3(PI / 2 - angle, 0, 0)
		)
	fan.generate_normals()
	fan.index()
	piece(fan.commit(), spring - Vector3(0.07, 0, 0), glass)
	for z in [-1.75, 1.75]:
		column(Vector3(-1.9, 6.6, z), 0.22, 4.55, trim)
	box(Vector3(-1.3, 5.1, 0), Vector3(2.6, 0.25, 4.0), trim)
	balustrade(Vector3(0, 5.25, -1.9), Vector3(0, 5.25, 1.9))
	# Triangular pediment and the vaulted door beneath the terrace.
	var pediment := SurfaceTool.new()
	pediment.begin(Mesh.PRIMITIVE_TRIANGLES)
	for point in [Vector3(-1.9, 9.05, -3.1), Vector3(-1.9, 10.5, 0), Vector3(-1.9, 9.05, 3.1)]:
		pediment.add_vertex(point)
	pediment.generate_normals()
	pediment.index()
	piece(pediment.commit(), Vector3.ZERO, stone)
	for side in [-1, 1]:
		var rake := BoxMesh.new()
		rake.size = Vector3(0.38, 0.20, 3.58)
		piece(rake, Vector3(-1.78, 9.79, 1.55 * side), trim, Vector3(side * atan2(1.45, 3.1), 0, 0))
	box(Vector3(-1.80, 9.09, 0), Vector3(0.4, 0.18, 6.4), trim)
	# A carved rosette catches light under the apex of the central pediment.
	for i in 8:
		var a := TAU * i / 8
		var petal := BoxMesh.new()
		petal.size = Vector3(0.11, 0.37, 0.16)
		piece(petal, Vector3(-1.72, 9.62 + 0.21 * cos(a), 0.21 * sin(a)), trim, Vector3(a, 0, 0))
	# Raised terrace leaves the two flights open at each end.
	box(Vector3(-0.75, 1.8, 0), Vector3(4.5, 3.6, 24), shadow, true)
	box(Vector3(-0.75, 3.62, 0), Vector3(4.8, 0.12, 24.2), trim)
	for side in [-1.0, 1.0]:
		balustrade(Vector3(1.6, 3.7, side * 2.55), Vector3(1.6, 3.7, side * 6))
	build_portico()
	# Reference video 00:40: paired recessed vaults, concentric mouldings and broad pier.
	ornament(Vector3(1.535, 1.63, 0), Vector2(4.15, 3.26), "arches")
	# Rounded landing slabs connect each lower stair run to the forecourt.
	for z in [-17.0, -14.0, -5.0, 5.0, 14.0, 17.0]:
		box(Vector3(-2.25, 0.24, z), Vector3(0.9, 0.48, 1.8), shadow)
		box(Vector3(-2.25, 0.56, z), Vector3(0.65, 0.2, 1.5), green)
	for z in [-17.5, -13.7, -6, 6, 13.7, 17.5]:
		column(Vector3(-2.35, 9.7, z), 0.2, 0.85, trim)
		ornament(Vector3(-2.35, 10.2, z), Vector2(0.65, 0.70), "ivy", -PI / 4)


func build_portico() -> void:
	# A half-round belvedere, open underneath. The rear half of the slab
	# overlaps the existing terrace so its walkable top has no seam.
	var center := Vector3(1.48, 0, 0)
	var portico := StaticBody3D.new()
	portico.name = "Portico"
	architecture.add_child(portico)
	var deck := CylinderMesh.new()
	deck.top_radius = 2.65
	deck.bottom_radius = 2.62
	deck.radial_segments = 24
	deck.rings = 0
	deck.height = 0.26
	var slab_at := center + Vector3.UP * 3.54
	piece(deck, slab_at, trim)
	var slab := CylinderShape3D.new()
	slab.radius = 2.63
	slab.height = deck.height
	collision(slab_at, slab, Vector3.ZERO, portico)
	var last := Vector3.ZERO
	for index in 4:
		var angle := -PI / 2 + index * PI / 3
		var foot := center + Vector3(cos(angle), 0, sin(angle)) * 2.52
		column(foot + Vector3.UP * 1.03, 0.24, 2.06, stone)
		box(foot + Vector3.UP * 0.16, Vector3(0.62, 0.32, 0.62), shadow)
		box(foot + Vector3.UP * 1.98, Vector3(0.66, 0.22, 0.66), trim)
		var pier := BoxShape3D.new()
		pier.size = Vector3(0.55, 2.15, 0.55)
		collision(foot + Vector3.UP * 1.07, pier, Vector3.ZERO, portico)
		if index > 0:
			portico_arch(last, foot)
		last = foot
	# Curve the stone coping and its balusters around the three open bays.
	for index in 18:
		var angle := -PI / 2 + (index + 0.5) * PI / 18
		var rim := center + Vector3(cos(angle), 0, sin(angle)) * 2.55
		carved_post(rim + Vector3.UP * 3.67)
		var cap := BoxMesh.new()
		cap.size = Vector3(0.28, 0.14, 0.50)
		piece(cap, rim + Vector3.UP * 4.58, trim, Vector3(0, -angle, 0))
		var rail := BoxShape3D.new()
		rail.size = Vector3(0.24, 0.91, 0.49)
		collision(rim + Vector3.UP * 4.12, rail, Vector3(0, -angle, 0), portico)


func portico_arch(start: Vector3, end: Vector3) -> void:
	var span := end - start
	var tangent := span.normalized()
	var outward := Vector3(tangent.z, 0, -tangent.x)
	var origin := (start + end) / 2 + Vector3.UP * 2.04
	# Individually cut voussoirs, including a projecting central keystone.
	for index in 9:
		var front := PackedVector3Array()
		for i in [index, index + 1]:
			var angle: float = PI * i / 9
			var radial := tangent * cos(angle) * (span.length() * 0.5 - 0.21)
			radial += Vector3.UP * sin(angle) * 0.92
			front.append(origin + radial)
			front.append(origin + radial * 1.23 + Vector3.UP * 0.06)
		var mesh := SurfaceTool.new()
		mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
		var lip := 0.25 if index == 4 else 0.18
		for vertex in [0, 1, 2, 2, 1, 3]:
			mesh.add_vertex(front[vertex] + outward * lip)
		mesh.generate_normals()
		mesh.index()
		piece(mesh.commit(), Vector3.ZERO, trim if index % 3 == 1 else stone)
		var fill := SurfaceTool.new()
		fill.begin(Mesh.PRIMITIVE_TRIANGLES)
		var high_a := Vector3(front[1].x, 3.51, front[1].z)
		var high_b := Vector3(front[3].x, 3.51, front[3].z)
		for v in [front[1], high_a, front[3], front[3], high_a, high_b]:
			fill.add_vertex(v + outward * 0.10)
		# The shaded intrados gives each opening depth from the forecourt.
		for v in [
			front[0] + outward * lip,
			front[2] + outward * lip,
			front[0] - outward * 0.22,
			front[0] - outward * 0.22,
			front[2] + outward * lip,
			front[2] - outward * 0.22
		]:
			fill.add_vertex(v)
		fill.generate_normals()
		fill.index()
		piece(fill.commit(), Vector3.ZERO, shadow)


func build_stairs() -> void:
	for z in [-9.0, 9.0]:
		var landing := CylinderMesh.new()
		landing.top_radius = 2.25
		landing.bottom_radius = 2.25
		landing.height = 0.16
		landing.radial_segments = 32
		landing.rings = 1
		piece(landing, Vector3(5.85, 0.08, z), stone)
		for index in 9:
			var angle := -PI / 2.0 + float(index) * PI / 8.0
			var rail_position := Vector3(5.85 + cos(angle) * 2.0, 0.42, z + sin(angle) * 2.0)
			var post_base := rail_position - Vector3.UP * 0.34
			carved_post(post_base, 0.90)
			if index == 0:
				var post_shape := CylinderShape3D.new()
				post_shape.height = 0.90
				post_shape.radius = 0.13
				collision(post_base + Vector3.UP * 0.45, post_shape)
		for step in 18:
			var height := (18 - step) * 0.2
			box(Vector3(1.5 + step * 0.24, height / 2, z), Vector3(0.26, height, 4.2), stone)
			box(Vector3(1.5 + step * 0.24, height, z), Vector3(0.31, 0.07, 4.3), trim)
			box(Vector3(1.63 + step * 0.24, height - 0.075, z), Vector3(0.027, 0.055, 4.2), shadow)
		var ramp := ConvexPolygonShape3D.new()
		ramp.points = PackedVector3Array(
			[
				Vector3(1.35, 0, z - 2.1),
				Vector3(1.35, 3.7, z - 2.1),
				Vector3(5.85, 0, z - 2.1),
				Vector3(1.35, 0, z + 2.1),
				Vector3(1.35, 3.7, z + 2.1),
				Vector3(5.85, 0, z + 2.1)
			]
		)
		collision(Vector3.ZERO, ramp)
		for side in [-1.0, 1.0]:
			for index in 13:
				var x := 1.4 + index * 0.35
				var y := 3.6 * (1.0 - float(index) / 12)
				var post_base := Vector3(x, y + 0.08, z + side * 2.15)
				carved_post(post_base, 0.88)
				var post_shape := CylinderShape3D.new()
				post_shape.height = 0.88
				post_shape.radius = 0.13
				collision(post_base + Vector3.UP * 0.44, post_shape)
			# Continuous sloped handrail, following the real stair flights.
			var rail := BoxMesh.new()
			rail.size = Vector3(5.58, 0.16, 0.30)
			var rail_at := Vector3(3.5, 2.82, z + side * 2.15)
			var rail_rotation := Vector3(0, 0, -atan2(3.6, 4.2))
			piece(rail, rail_at, trim, rail_rotation)
			var rail_shape := BoxShape3D.new()
			rail_shape.size = rail.size
			collision(rail_at, rail_shape, rail_rotation)
			statue(Vector3(5.9, 0, z + side * 2.25))


func statue(base: Vector3) -> void:
	# A broad pedestal, draped figure and bent arms, as seen beside the stair flights.
	for height in [0.10, 0.83, 0.96]:
		box(base + Vector3.UP * height, Vector3(0.85, 0.13, 0.85), trim)
	box(base + Vector3.UP * 0.48, Vector3(0.66, 0.65, 0.66), stone)
	var pedestal := BoxShape3D.new()
	pedestal.size = Vector3(0.72, 0.96, 0.72)
	collision(base + Vector3.UP * 0.48, pedestal)
	# Robes stand in the round so the stair guardians have a silhouette from
	# both the isometric approach and a player's low-angle view through the arches.
	var robe := CylinderMesh.new()
	robe.top_radius = 0.16
	robe.bottom_radius = 0.30
	robe.radial_segments = 7
	robe.rings = 0
	robe.height = 0.82
	piece(robe, base + Vector3.UP * 1.40, stone)
	for crease in [-0.12, 0.02, 0.14]:
		column(base + Vector3(0.14, 1.41, crease), 0.047, 0.70, trim)
	var shoulders := SphereMesh.new()
	shoulders.radius = 0.25
	shoulders.height = 0.54
	shoulders.radial_segments = 8
	shoulders.rings = 3
	piece(shoulders, base + Vector3.UP * 1.91, trim)
	var head := SphereMesh.new()
	head.radius = 0.145
	head.height = 0.36
	head.radial_segments = 8
	head.rings = 3
	piece(head, base + Vector3(0.04, 2.28, 0), trim)
	var inward := signf(base.z)
	for side in [-1.0, 1.0]:
		var arm := CylinderMesh.new()
		arm.height = 0.38
		arm.top_radius = 0.09
		arm.bottom_radius = 0.065
		arm.radial_segments = 6
		arm.rings = 0
		piece(arm, base + Vector3(0.08, 1.92, 0.22 * side), stone, Vector3(0.25 * side, 0, 0.45))
		piece(
			arm,
			base + Vector3(0.20, 1.83, 0.18 * side),
			trim,
			Vector3(inward * 0.65, 0, -1.1 if side == inward else -0.4)
		)


func build_gallery_details() -> void:
	# Pale pink wall panels and continuous frames from video 00:13 and 01:19.
	for z in range(-18, 19, 2):
		if abs(z) < 3:
			continue
		box(Vector3(-2.96, 6.35, z + 0.85), Vector3(0.10, 3.8, 0.48), plaster)
		for y in [4.35, 8.35]:
			box(Vector3(-2.60, y, z), Vector3(0.25, 0.12, 1.48), trim)
	for z in [-10.0, 10.0]:
		# Projecting glazed galleries have visible end returns, pilasters and cornices.
		for side in [-1.0, 1.0]:
			box(Vector3(-2.42, 6.7, z + side * 3.2), Vector3(0.55, 4.85, 0.35), trim)
			box(Vector3(-2.52, 10.4, z + side * 3.2), Vector3(0.42, 3.25, 0.32), trim)
		for y in [4.15, 8.7, 9.05, 11.92]:
			box(Vector3(-2.25, y, z), Vector3(0.8, 0.18, 7.15), trim)
		for offset in [-2.1, 0.0, 2.1]:
			window(Vector3(-2.35, 6.45, z + offset), 1.85, 3.8)
		for end_z in [z - 3.28, z + 3.28]:
			for x in [-4.0, -5.8, -7.6]:
				ornament(Vector3(x, 10.35, end_z), Vector2(1.6, 2.85), "window", PI / 2)
		balustrade(Vector3(-2.05, 8.95, z - 3.3), Vector3(-2.05, 8.95, z + 3.3))
	for z in [-17.0, -15.0, -5.0, 5.0, 15.0, 17.0]:
		# Roofline balustrades between the raised pavilions.
		balustrade(Vector3(-2.7, 9.25, z - 0.9), Vector3(-2.7, 9.25, z + 0.9))
	for z in [-1.75, 1.75]:
		for y in [4.55, 8.75]:
			box(Vector3(-1.85, y, z), Vector3(0.58, 0.23, 0.58), trim)
	# Brass double doors clearly mark the authorized dream-salon entrance on the terrace.
	box(Vector3(-2.82, 4.95, 3.8), Vector3(0.18, 2.55, 1.7), glass)
	for z in [3.0, 3.8, 4.6]:
		box(Vector3(-2.69, 4.95, z), Vector3(0.12, 2.65, 0.07), gold)
	box(Vector3(-2.67, 6.30, 3.8), Vector3(0.28, 0.16, 1.95), trim)
	for z in [3.63, 3.97]:
		column(Vector3(-2.58, 4.95, z), 0.035, 0.3, gold)


func paving_compass(at: Vector3) -> void:
	# An inlaid brass rose on slate marks the garden map exit.
	var disk := CylinderMesh.new()
	disk.radial_segments = 32
	disk.rings = 0
	disk.height = 0.028
	disk.top_radius = 0.87
	disk.bottom_radius = 0.87
	piece(disk, at, gold)
	var field := disk.duplicate() as CylinderMesh
	field.top_radius = 0.79
	field.bottom_radius = 0.79
	piece(field, at + Vector3.UP * 0.014, slate)
	for tip in 8:
		var angle := tip * TAU / 8
		var point := Vector3(cos(angle), 0, sin(angle))
		var crosswise := Vector3(-point.z, 0, point.x)
		var length := 0.74 if tip % 2 == 0 else 0.48
		for side in [-1, 1]:
			var facet := SurfaceTool.new()
			facet.begin(Mesh.PRIMITIVE_TRIANGLES)
			facet.add_vertex(Vector3.ZERO)
			facet.add_vertex(point * length)
			facet.add_vertex(point * 0.18 + crosswise * 0.14 * side)
			facet.generate_normals()
			facet.index()
			piece(facet.commit(), at + Vector3.UP * 0.034, trim if side < 0 else gold)


func build_garden_furniture() -> void:
	var timber := paint(Color("624b36"))
	var iron := paint(Color("263e3b"))
	for z in [-19.0, 19.0]:
		for x in [6.0, 10.0]:
			box(Vector3(x, 0.52, z), Vector3(2.5, 0.16, 0.72), timber, true)
			for slat in 3:
				box(Vector3(x, 0.92 + slat * 0.14, z - 0.35), Vector3(2.5, 0.10, 0.09), timber)
			for side in [-1.0, 1.0]:
				box(Vector3(x + side, 0.27, z), Vector3(0.09, 0.5, 0.62), iron)
				box(Vector3(x + side, 0.7, z - 0.35), Vector3(0.07, 1.0, 0.09), iron)
		for x in [3.0, 14.0]:
			var lantern := Node3D.new()
			lantern.set_script(preload("res://world/pixel_lantern.gd"))
			lantern.position = Vector3(x, 0.04, z)
			architecture.add_child(lantern)


func build_garden() -> void:
	var grass: ShaderMaterial = load("res://world/vegetation/grass.tres")
	var paving := paint(Color("a7a58f"), 3)
	box(Vector3(2, -0.20, 0), Vector3(48, 0.4, 58), grass, true)
	box(Vector3(8, 0.015, 0), Vector3(15, 0.035, 46), paving)
	for z in [-12.0, 12.0]:
		box(Vector3(13, 0.22, z), Vector3(4.5, 0.45, 10.5), shadow, true)
		box(Vector3(13, 0.46, z), Vector3(4.2, 0.08, 10.2), grass)
		for side in [-1.0, 1.0]:
			box(Vector3(13 + side * 1.9, 0.75, z), Vector3(0.5, 0.65, 9.7), green)
		for offset in [-3.5, 0.0, 3.5]:
			add_plant(Vector3(13, 0.5, z + offset), "camellia", 0.75)
	for i in 24:
		add_plant(Vector3(16.5 + sin(i * 2.0), 0, -23.0 + i * 2), "fern", 1.1)
	# Layer mature woodland around the forecourt, leaving stair and travel routes open.
	for i in 18:
		var z := -26.0 + i * 3.0
		add_plant(
			Vector3(20.5 + sin(i * 2.3) * 2.2, 0, z),
			["cedar", "metasequoia", "magnolia"][i % 3],
			0.75 + (i % 3) * 0.12
		)
	for i in 10:
		add_plant(Vector3(-17.5, 0, -25.0 + i * 5.3), "metasequoia", 1.0)
	for z in [-25.0, 25.0]:
		for x in [-9.0, -2.0, 7.0, 14.0]:
			add_plant(Vector3(x, 0, z), "cedar" if x < 0 else "magnolia", 0.9)
	# Pixel leaf clusters follow the hanging ivy in video 00:40, not spherical blobs.
	for side in [-1.0, 1.0]:
		for i in 4:
			ornament(
				Vector3(1.56 + i * 0.003, 1.7 - i * 0.22, side * (2.45 + i * 0.45)),
				Vector2(0.95, 2.8 - i * 0.22),
				"ivy"
			)
	# Low physical perimeter makes the modeled boundary unambiguous.
	for z in [-28.5, 28.5]:
		box(Vector3(2, 0.4, z), Vector3(48, 0.8, 0.6), shadow, true)
	for x in [-21.5, 25.5]:
		box(Vector3(x, 0.4, 0), Vector3(0.6, 0.8, 58), shadow, true)


func add_plant(at: Vector3, kind: String, size_factor: float) -> void:
	var plant: Node3D = load("res://world/vegetation/%s.tscn" % kind).instantiate()
	plant.position = at
	plant.scale = Vector3.ONE * size_factor
	architecture.add_child(plant)
