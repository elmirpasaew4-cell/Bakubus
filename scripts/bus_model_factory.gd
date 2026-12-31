extends RefCounted
class_name BusModelFactory

const DETAIL_BUILDER := preload("res://scripts/bus_model_detail_builder.gd")

const BODY_COLOR := Color("#e8ecee")
const LOWER_COLOR := Color("#26323a")
const GLASS_COLOR := Color("#17313d")
const TRIM_COLOR := Color("#11191e")
const LIGHT_COLOR := Color("#e7f2ff")
const RED_COLOR := Color("#b51f2b")
const BYD_BLUE := Color("#176b9d")

static func _material(color: Color, metallic := 0.0, roughness := 0.55) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.metallic = metallic
	m.roughness = roughness
	return m

static func _box(parent: Node3D, name: String, pos: Vector3, size: Vector3, mat: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var node := MeshInstance3D.new()
	node.name = name
	node.mesh = mesh
	node.material_override = mat
	node.position = pos
	parent.add_child(node)
	return node

static func _cylinder(parent: Node3D, name: String, pos: Vector3, radius: float, depth: float, mat: Material) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = depth
	mesh.radial_segments = 20
	var node := MeshInstance3D.new()
	node.name = name
	node.mesh = mesh
	node.material_override = mat
	node.position = pos
	node.rotation.z = PI * 0.5
	parent.add_child(node)

static func _body_shell(parent: Node3D, name: String, center_z: float, segment_length: float, width: float, bottom: float, top: float, material: Material) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var half_segment := segment_length * 0.5
	var z_positions := [-half_segment, -half_segment + 0.18, -half_segment + 0.55, half_segment - 0.55, half_segment - 0.18, half_segment]
	var width_scales := [0.91, 0.97, 1.0, 1.0, 0.97, 0.91]
	var ring_size := 8
	for section in range(z_positions.size()):
		var section_width: float = width * width_scales[section]
		var points := [
			Vector2(-section_width * 0.5 + 0.12, bottom),
			Vector2(section_width * 0.5 - 0.12, bottom),
			Vector2(section_width * 0.5, bottom + 0.12),
			Vector2(section_width * 0.5, top - 0.18),
			Vector2(section_width * 0.5 - 0.18, top),
			Vector2(-section_width * 0.5 + 0.18, top),
			Vector2(-section_width * 0.5, top - 0.18),
			Vector2(-section_width * 0.5, bottom + 0.12)
		]
		for point in points:
			surface.add_vertex(Vector3(point.x, point.y, center_z + float(z_positions[section])))
	for section in range(z_positions.size() - 1):
		for edge in range(ring_size):
			var next_edge := (edge + 1) % ring_size
			var a := section * ring_size + edge
			var b := section * ring_size + next_edge
			var c := (section + 1) * ring_size + next_edge
			var d := (section + 1) * ring_size + edge
			surface.add_index(a)
			surface.add_index(b)
			surface.add_index(c)
			surface.add_index(a)
			surface.add_index(c)
			surface.add_index(d)
	var front_center := z_positions.size() * ring_size
	surface.add_vertex(Vector3(0, (bottom + top) * 0.5, center_z - half_segment))
	var rear_center := front_center + 1
	surface.add_vertex(Vector3(0, (bottom + top) * 0.5, center_z + half_segment))
	for edge in range(ring_size):
		var next_edge := (edge + 1) % ring_size
		surface.add_index(front_center)
		surface.add_index(next_edge)
		surface.add_index(edge)
		var rear_base := (z_positions.size() - 1) * ring_size
		surface.add_index(rear_center)
		surface.add_index(rear_base + edge)
		surface.add_index(rear_base + next_edge)
	surface.generate_normals()
	var mesh := surface.commit()
	var node := MeshInstance3D.new()
	node.name = name
	node.mesh = mesh
	node.material_override = material
	parent.add_child(node)

static func _add_door_marking(parent: Node3D, side: float, z: float, bus_width: float, is_entry: bool) -> void:
	var texture_path := "res://assets/stencils/entry_girish.svg" if is_entry else "res://assets/stencils/exit_cixis.svg"
	var texture := load(texture_path) as Texture2D
	if texture == null:
		return
	var material := StandardMaterial3D.new()
	material.albedo_texture = texture
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	var quad := QuadMesh.new()
	quad.size = Vector2(0.28, 0.28) if is_entry else Vector2(0.46, 0.46)
	var decal := MeshInstance3D.new()
	decal.name = "DoorStencil_Entry" if is_entry else "DoorStencil_Exit"
	decal.mesh = quad
	decal.material_override = material
	decal.position = Vector3(side * (bus_width * 0.5 + 0.115), 2.78, z)
	decal.rotation.y = PI * 0.5 if side > 0.0 else -PI * 0.5
	parent.add_child(decal)
	var caption := Label3D.new()
	caption.name = "DoorStencilCaption"
	caption.text = "Giriş" if is_entry else "Çıxış"
	caption.font_size = 22
	caption.pixel_size = 0.0015
	caption.modulate = Color("#159447") if is_entry else Color("#e1262f")
	caption.outline_size = 4
	caption.position = Vector3(side * (bus_width * 0.5 + 0.12), 2.48, z)
	caption.rotation.y = PI * 0.5 if side > 0.0 else -PI * 0.5
	parent.add_child(caption)

static func _profile(record: Dictionary) -> Dictionary:
	var id := str(record.get("id", "")).to_lower()
	var name := str(record.get("name", "City bus"))
	var articulated := id.contains("b18") or (id.contains("procity") and id.contains("18")) or id.contains("kent_c_1875")
	var length := 12.0
	var width := 2.55
	var height := 3.30
	var wheelbase := 5.90
	var rear_wheelbase := 5.90
	var front_overhang := 2.70
	var rear_overhang := 3.60
	var doors := 3
	if id.contains("neocity"):
		length = 9.10
		width = 2.45
		height = 3.495
		wheelbase = 4.535
		front_overhang = 2.04
		rear_overhang = 2.525
		doors = 2
	elif id.contains("b10"):
		length = 10.50
		width = 2.55
		height = 3.27
		wheelbase = 5.80
		front_overhang = 2.60
		rear_overhang = 2.10
		doors = 2
	elif id.contains("bs090") or id.contains("citibus") or id.contains("zk6890"):
		length = 10.50
		doors = 2
	elif id.contains("procity") and id.contains("18"):
		length = 18.10
		width = 2.55
		height = 3.45
		wheelbase = 5.85
		front_overhang = 2.84
		rear_overhang = 3.40
		doors = 4
		articulated = true
	elif id.contains("procity"):
		length = 12.09
		width = 2.55
		height = 3.10
		wheelbase = 5.85
		front_overhang = 2.84
		rear_overhang = 3.40
		doors = 3
	elif id.contains("b18"):
		length = 18.0
		width = 2.55
		doors = 4
		articulated = true
	elif id.contains("b12") or id.contains("k9u") or id.contains("citiport") or id.contains("urbanway") or id.contains("xml6125") or id.contains("kent_c_12"):
		length = 12.0
		doors = 3
	if record.has("length_m") and (record.get("length_m") is int or record.get("length_m") is float):
		length = float(record.get("length_m"))
	if record.has("width_m") and (record.get("width_m") is int or record.get("width_m") is float):
		width = float(record.get("width_m"))
	if record.has("height_m") and (record.get("height_m") is int or record.get("height_m") is float):
		height = float(record.get("height_m"))
	if record.has("wheelbase_m") and (record.get("wheelbase_m") is int or record.get("wheelbase_m") is float):
		wheelbase = float(record.get("wheelbase_m"))
	if record.has("rear_wheelbase_m") and (record.get("rear_wheelbase_m") is int or record.get("rear_wheelbase_m") is float):
		rear_wheelbase = float(record.get("rear_wheelbase_m"))
	if record.has("front_overhang_m") and (record.get("front_overhang_m") is int or record.get("front_overhang_m") is float):
		front_overhang = float(record.get("front_overhang_m"))
	if record.has("rear_overhang_m") and (record.get("rear_overhang_m") is int or record.get("rear_overhang_m") is float):
		rear_overhang = float(record.get("rear_overhang_m"))
	if record.has("doors") and record.get("doors") is int:
		doors = int(record.get("doors"))
	if record.has("articulated") and record.get("articulated") is bool:
		articulated = bool(record.get("articulated"))
	var fuel := str(record.get("fuel", "unknown")).to_lower()
	var electric := fuel.contains("electric") or id.contains("byd")
	var brand_color := Color("#138b59") if id.contains("byd") else Color("#e7e9e8")
	if id.contains("golden_dragon"):
		brand_color = Color("#e5e8eb")
	if id.contains("bmc"):
		brand_color = Color("#e7e9e8")
	return {"id": id, "name": name, "length": length, "width": width, "height": height, "wheelbase": wheelbase, "rear_wheelbase": rear_wheelbase, "front_overhang": front_overhang, "rear_overhang": rear_overhang, "doors": doors, "articulated": articulated, "electric": electric, "brand_color": brand_color}

static func create_bus(record: Dictionary) -> Node3D:
	var p := _profile(record)
	var root := Node3D.new()
	root.name = "Bus3D_" + str(p.id)
	var length: float = p.length
	var width: float = float(p.width)
	var height: float = float(p.height)
	var id: String = str(p.id).to_lower()
	var half := length * 0.5
	var body_mat := _material(p.brand_color, 0.10, 0.34)
	# Keep the generated shell visible from either side while its normals are refined.
	body_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var lower_mat := _material(LOWER_COLOR)
	var glass_mat := _material(GLASS_COLOR, 0.32, 0.16)
	var trim_mat := _material(TRIM_COLOR)
	var light_mat := _material(LIGHT_COLOR, 0.1, 0.2)
	var wheel_mat := _material(Color("#101316"), 0.0, 0.9)
	var rim_mat := _material(Color("#9aa5aa"), 0.65, 0.28)

	# Main low-floor chassis and body silhouette.
	_box(root, "Lower_chassis", Vector3(0, 0.92, 0), Vector3(width, 0.72, length - 0.35), lower_mat)
	var body_bottom := 0.945
	var body_top := height - 0.15
	var body_center := (body_bottom + body_top) * 0.5
	var body_height := body_top - body_bottom
	var roof_y := height - 0.06
	if bool(p.articulated):
		_body_shell(root, "Front_body_section", -length * 0.255, length * 0.47, width, body_bottom, body_top, body_mat)
		_body_shell(root, "Rear_body_section", length * 0.255, length * 0.47, width, body_bottom, body_top, body_mat)
		_box(root, "Front_roof_section", Vector3(0, roof_y, -length * 0.255), Vector3(width - 0.08, 0.12, length * 0.47), body_mat)
		_box(root, "Rear_roof_section", Vector3(0, roof_y, length * 0.255), Vector3(width - 0.08, 0.12, length * 0.47), body_mat)
	else:
		_body_shell(root, "Main_body", 0.0, length - 0.25, width, body_bottom, body_top, body_mat)
		_box(root, "Roof", Vector3(0, roof_y, 0), Vector3(width - 0.08, 0.12, length - 0.3), body_mat)

	# Guaranteed visible fallback body: a standard BoxMesh sits just inside the
	# contoured shell. If the procedural SurfaceTool mesh fails on a mobile GPU,
	# this opaque unshaded body still renders instead of leaving only labels.
	var fallback_mat := _material(p.brand_color, 0.0, 0.78)
	fallback_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fallback_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_box(root, "Visible_Body_Fallback", Vector3(0, body_center, 0), Vector3(width - 0.22, body_height - 0.16, length - 0.70), fallback_mat)

	var front_windscreen := _box(root, "Front_windscreen", Vector3(0, body_center + 0.60, -half + 0.08), Vector3(width - 0.48, minf(1.02, body_height * 0.46), 0.055), glass_mat)
	front_windscreen.rotation.x = deg_to_rad(11.0)
	_box(root, "Rear_window", Vector3(0, body_center + 0.43, half - 0.08), Vector3(width - 0.62, minf(0.85, body_height * 0.38), 0.055), glass_mat)
	_box(root, "Front_destination_display", Vector3(0, height - 0.18, -half + 0.035), Vector3(1.42, 0.22, 0.045), trim_mat)
	_box(root, "Front_bumper", Vector3(0, 0.78, -half - 0.02), Vector3(width, 0.28, 0.18), lower_mat)
	_box(root, "Rear_bumper", Vector3(0, 0.78, half + 0.02), Vector3(width, 0.28, 0.18), lower_mat)
	for x in [-0.82, 0.82]:
		_box(root, "Headlamp", Vector3(x, 1.0, -half - 0.12), Vector3(0.34, 0.18, 0.07), light_mat)
		_box(root, "Tail_lamp", Vector3(x, 1.05, half + 0.12), Vector3(0.22, 0.42, 0.07), _material(RED_COLOR))

	# Window bays on both sides.
	var window_count := maxi(3, int(length / 1.35))
	for side in [-1.0, 1.0]:
		# Dark continuous glazing band and Baku operator paint.
		_box(root, "Side_Glazing_Band", Vector3(side * (width * 0.5 + 0.018), body_center + 0.55, 0), Vector3(0.045, 1.10, length - 1.15), trim_mat)
		if id.contains("bmc"):
			_box(root, "BMC_Red_Lower_Livery", Vector3(side * (width * 0.5 + 0.028), 1.58, 0), Vector3(0.055, 0.48, length - 1.15), _material(Color("#b51f2b"), 0.08, 0.38))
		for i in range(window_count):
			var z := -half + 1.0 + float(i) * ((length - 2.0) / float(maxi(1, window_count - 1)))
			var near_door := false
			if int(p.doors) == 2:
				near_door = abs(z - (-half + 1.55)) < 0.82 or abs(z - (half - 1.55)) < 0.82
			elif int(p.doors) == 3:
				near_door = abs(z - (-half + 1.55)) < 0.82 or abs(z) < 0.82 or abs(z - (half - 1.55)) < 0.82
			else:
				near_door = abs(z - (-half + 1.45)) < 0.78 or abs(z + 3.1) < 0.78 or abs(z - 3.1) < 0.78 or abs(z - (half - 1.45)) < 0.78
			if near_door or (bool(p.articulated) and abs(z) < 0.65):
				continue
			_box(root, "Side_window_%s_%s" % [str(side), str(i)], Vector3(side * (width * 0.5 + 0.052), body_center + 0.55, z), Vector3(0.035, minf(0.94, body_height * 0.42), 0.92), glass_mat)
		_box(root, "Side_skirt", Vector3(side * (width * 0.5 + 0.015), 1.36, 0), Vector3(0.045, 0.28, length - 0.45), lower_mat)

	# Door modules: two on short B10/Neocity types, three on 12 m, four on articulated types.
	var door_z: Array[float] = []
	if int(p.doors) == 2:
		door_z = [-half + 1.55, half - 1.55]
	elif int(p.doors) == 3:
		door_z = [-half + 1.55, 0.0, half - 1.55]
	else:
		door_z = [-half + 1.45, -3.1, 3.1, half - 1.45]
	for side in [1.0]:
		for i in range(door_z.size()):
			var z: float = door_z[i]
			_box(root, "Door_frame_%s_%s" % [str(side), str(i)], Vector3(side * (width * 0.5 + 0.045), body_center - 0.04, z), Vector3(0.07, 2.05, 0.88), trim_mat)
			_box(root, "Door_glass_%s_%s" % [str(side), str(i)], Vector3(side * (width * 0.5 + 0.085), body_center + 0.41, z), Vector3(0.035, 0.94, 0.72), glass_mat)
			_box(root, "Door_lower_%s_%s" % [str(side), str(i)], Vector3(side * (width * 0.5 + 0.085), body_center - 0.40, z), Vector3(0.035, 0.52, 0.72), body_mat)
			_add_door_marking(root, side, z, width, i == 0)

	# Wheels, hubs and wheel arches are placed by axle position.
	var axle_positions: Array[float] = []
	if bool(p.articulated):
		if id.contains("procity") and id.contains("18"):
			var front_axle := -half + float(p.front_overhang)
			axle_positions = [front_axle, front_axle + float(p.wheelbase), front_axle + float(p.wheelbase) + float(p.rear_wheelbase)]
		else:
			axle_positions = [-float(p.wheelbase) * 0.5, 0.0, float(p.wheelbase) * 0.5]
	else:
		if id.contains("neocity") or id.contains("procity"):
			axle_positions = [-half + float(p.front_overhang), half - float(p.rear_overhang)]
		else:
			axle_positions = [-float(p.wheelbase) * 0.5, float(p.wheelbase) * 0.5]
	for z in axle_positions:
		for side in [-1.0, 1.0]:
			var x: float = float(side) * (width * 0.5 + 0.05)
			_cylinder(root, "Tyre", Vector3(x, 0.72, z), 0.58, 0.28, wheel_mat)
			_cylinder(root, "Wheel_hub", Vector3(x + side * 0.15, 0.72, z), 0.29, 0.035, rim_mat)
			_cylinder(root, "Wheel_hub_cap", Vector3(x + side * 0.176, 0.72, z), 0.105, 0.04, lower_mat)
			for bolt_index in range(6):
				var bolt_angle := TAU * float(bolt_index) / 6.0
				var bolt := MeshInstance3D.new()
				var bolt_mesh := SphereMesh.new()
				bolt_mesh.radius = 0.032
				bolt_mesh.height = 0.064
				bolt.mesh = bolt_mesh
				bolt.material_override = rim_mat
				bolt.position = Vector3(x + side * 0.18, 0.72 + cos(bolt_angle) * 0.205, z + sin(bolt_angle) * 0.205)
				root.add_child(bolt)
			# Segmented wheel-arch lips follow the actual axle positions.
			for segment in range(9):
				var angle := PI * float(segment) / 8.0
				var arch_y := 0.72 + 0.59 * sin(angle)
				var arch_z := z + 0.59 * cos(angle)
				var arch := _box(root, "Wheel_Arch_Lip", Vector3(side * (width * 0.5 + 0.025), arch_y, arch_z), Vector3(0.055, 0.095, 0.30), trim_mat)
				arch.rotation.x = -angle + PI * 0.5

	# Articulated rear section and flexible bellows.
	if bool(p.articulated):
		var joint_mat := _material(Color("#252b30"))
		_box(root, "Articulation_bellows", Vector3(0, 2.1, 0), Vector3(width - 0.12, 2.25, 0.8), joint_mat)
		for z in [-0.28, -0.08, 0.12, 0.32]:
			_box(root, "Bellows_rib", Vector3(0, 2.1, z), Vector3(width - 0.04, 2.3, 0.055), _material(Color("#454c50")))

	# Interior glimpse through windows: floor, seat bases and paired seat backs.
	_box(root, "Interior_floor", Vector3(0, 1.35, 0), Vector3(width - 0.25, 0.12, length - 0.6), _material(Color("#565d61")))
	var seat_mat := _material(Color("#344f63"))
	for z in range(-int(length / 2.0) + 2, int(length / 2.0) - 1, 2):
		for x in [-0.72, 0.72]:
			_box(root, "Seat", Vector3(x, 1.72, float(z)), Vector3(0.48, 0.72, 0.5), seat_mat)
	# Roof equipment is a restrained placeholder until exact vehicle reference is available.
	if not bool(p.electric) and str(record.get("fuel", "")).to_lower().contains("cng"):
		_box(root, "CNG_roof_module", Vector3(0, 3.48, 0.15), Vector3(1.35, 0.18, length * 0.42), lower_mat)
	else:
		_box(root, "HVAC_roof_module", Vector3(0, height + 0.01, 0), Vector3(1.25, 0.18, 1.5), lower_mat)

	var label := Label3D.new()
	label.text = "3D SILHOUETTE PREVIEW\n" + str(p.name)
	label.position = Vector3(0, height + 0.55, 0)
	label.font_size = 32
	label.modulate = Color("#ffffff")
	root.add_child(label)
	DETAIL_BUILDER.build(root, record, p)
	return root
