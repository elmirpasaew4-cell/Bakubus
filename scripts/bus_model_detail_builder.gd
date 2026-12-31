extends RefCounted
class_name BakuBusDetailBuilder

static func mat(color: Color, metallic := 0.0, roughness := 0.42) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.metallic = metallic
	m.roughness = roughness
	return m

static func box(parent: Node3D, name: String, pos: Vector3, size: Vector3, material: Material, rot := Vector3.ZERO) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var node := MeshInstance3D.new()
	node.name = name
	node.mesh = mesh
	node.material_override = material
	node.position = pos
	node.rotation_degrees = rot
	parent.add_child(node)
	return node

static func cylinder(parent: Node3D, name: String, pos: Vector3, radius: float, height: float, material: Material) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 24
	var node := MeshInstance3D.new()
	node.name = name
	node.mesh = mesh
	node.material_override = material
	node.position = pos
	node.rotation_degrees.x = 90.0
	parent.add_child(node)

static func build(root: Node3D, record: Dictionary, profile: Dictionary) -> void:
	var id := str(profile.get("id", "")).to_lower()
	var length: float = float(profile.get("length", 12.0))
	var half := length * 0.5
	var width: float = float(profile.get("width", 2.55))
	var electric := bool(profile.get("electric", false))
	var dark := mat(Color("#11191e"), 0.12, 0.3)
	var black_glass := mat(Color("#0b202a"), 0.22, 0.16)
	var silver := mat(Color("#aeb9bf"), 0.72, 0.24)
	var lamp := mat(Color("#e9f4ff"), 0.05, 0.18)
	var red := mat(Color("#d51e2b"), 0.0, 0.25)
	var amber := mat(Color("#ffad27"), 0.0, 0.22)
	var accent := mat(Color("#176b9d") if id.contains("byd") else Color("#c8d0d4"), 0.42, 0.28)
	var front_z := -half - 0.115
	var rear_z := half + 0.115

	# Distinctive front fascia layers, split lamps and lower intake.
	box(root, "Front_Fascia_Upper", Vector3(0, 1.47, front_z), Vector3(2.22, 0.48, 0.12), dark)
	box(root, "Front_Fascia_Lower", Vector3(0, 0.98, front_z - 0.005), Vector3(2.30, 0.22, 0.13), dark)
	box(root, "Front_Intake", Vector3(0, 1.18, front_z - 0.075), Vector3(0.92, 0.16, 0.035), mat(Color("#26343b")))
	for side in [-1.0, 1.0]:
		box(root, "Headlamp_Main", Vector3(side * 0.91, 1.55, front_z - 0.09), Vector3(0.46, 0.22, 0.07), lamp)
		box(root, "Headlamp_Indicator", Vector3(side * 0.91, 1.29, front_z - 0.095), Vector3(0.36, 0.075, 0.07), amber)
		box(root, "Front_Fog_Lamp", Vector3(side * 0.91, 0.99, front_z - 0.08), Vector3(0.18, 0.10, 0.06), lamp)
		box(root, "Rear_Lamp_Stack", Vector3(side * 0.96, 1.55, rear_z), Vector3(0.22, 0.58, 0.08), red)
		box(root, "Rear_Indicator", Vector3(side * 0.96, 1.83, rear_z + 0.045), Vector3(0.22, 0.09, 0.035), amber)
		box(root, "Rear_Reverse_Lamp", Vector3(side * 0.96, 1.28, rear_z + 0.045), Vector3(0.18, 0.10, 0.035), lamp)

	# Brand badge and model-specific front signature.
	if id.contains("byd"):
		box(root, "BYD_Badge_Base", Vector3(0, 1.62, front_z - 0.105), Vector3(0.42, 0.10, 0.035), silver)
		var byd_badge := Label3D.new()
		byd_badge.text = "BYD"
		byd_badge.font_size = 26
		byd_badge.pixel_size = 0.0015
		byd_badge.modulate = Color("#18232a")
		byd_badge.position = Vector3(0, 1.59, front_z - 0.13)
		root.add_child(byd_badge)
	elif id.contains("bmc"):
		box(root, "BMC_Badge", Vector3(0, 1.62, front_z - 0.11), Vector3(0.48, 0.12, 0.04), silver)
		var bmc_badge := Label3D.new()
		bmc_badge.text = "BMC"
		bmc_badge.font_size = 25
		bmc_badge.pixel_size = 0.0015
		bmc_badge.modulate = Color("#20282d")
		bmc_badge.position = Vector3(0, 1.59, front_z - 0.14)
		root.add_child(bmc_badge)
	else:
		box(root, "Front_Brand_Trim", Vector3(0, 1.62, front_z - 0.1), Vector3(0.52, 0.07, 0.035), accent)

	# Model-family front signatures.
	if id.contains("byd"):
		if id.contains("b10"):
			box(root, "BYD_B10_Front_Blue_Band", Vector3(0, 1.78, front_z - 0.10), Vector3(1.78, 0.075, 0.045), accent)
			for side in [-1.0, 1.0]:
				box(root, "BYD_B10_Corner_Lamp", Vector3(side * 1.04, 1.42, front_z - 0.12), Vector3(0.13, 0.30, 0.055), lamp)
		elif id.contains("b12"):
			box(root, "BYD_B12_Wide_Front_Band", Vector3(0, 1.78, front_z - 0.10), Vector3(1.92, 0.09, 0.045), accent)
			box(root, "BYD_B12_Central_Intake", Vector3(0, 1.12, front_z - 0.12), Vector3(1.12, 0.12, 0.045), dark)
		elif id.contains("b18"):
			box(root, "BYD_B18_Front_Band", Vector3(0, 1.78, front_z - 0.10), Vector3(1.92, 0.09, 0.045), accent)
			box(root, "BYD_B18_Lower_Grille", Vector3(0, 1.12, front_z - 0.12), Vector3(1.25, 0.16, 0.045), dark)
		else:
			box(root, "BYD_K9_Front_Blue_Band", Vector3(0, 1.78, front_z - 0.10), Vector3(1.88, 0.08, 0.045), accent)
	elif id.contains("procity"):
		box(root, "BMC_Procity_Squared_Grille", Vector3(0, 1.15, front_z - 0.12), Vector3(1.35, 0.22, 0.045), dark)
		box(root, "BMC_Procity_Upper_Trim", Vector3(0, 1.80, front_z - 0.10), Vector3(1.72, 0.065, 0.04), silver)
	elif id.contains("neocity"):
		box(root, "BMC_Neocity_Compact_Grille", Vector3(0, 1.17, front_z - 0.12), Vector3(0.88, 0.18, 0.045), dark)

	# Windscreen wiper arms, mirrors, mirror stalks and side rub rails.
	for side in [-1.0, 1.0]:
		box(root, "Windscreen_Wiper", Vector3(side * 0.36, 2.22, front_z - 0.105), Vector3(0.72, 0.025, 0.025), dark, Vector3(0, 0, side * -8.0))
		box(root, "Mirror_Stalk", Vector3(side * 1.35, 2.78, -half + 0.72), Vector3(0.055, 0.055, 0.65), dark, Vector3(0, side * 8.0, 0))
		box(root, "Mirror_Housing", Vector3(side * 1.47, 2.83, -half + 0.42), Vector3(0.24, 0.28, 0.16), dark)
		box(root, "Mirror_Glass", Vector3(side * 1.48, 2.84, -half + 0.33), Vector3(0.17, 0.18, 0.025), black_glass)
		box(root, "Side_Rub_Rail", Vector3(side * (width * 0.5 + 0.019), 1.48, 0), Vector3(0.035, 0.055, length - 0.7), silver)

	# Vertical glazing pillars and door-edge details make the side less like a plain box.
	var panes := maxi(4, int(length / 1.25))
	for side in [-1.0, 1.0]:
		for i in range(panes):
			var z := -half + 0.8 + float(i) * (length - 1.6) / float(maxi(1, panes - 1))
			box(root, "Window_Pillar", Vector3(side * 1.294, 2.68, z), Vector3(0.035, 1.02, 0.055), dark)
		box(root, "Lower_Sill_Trim", Vector3(side * (width * 0.5 + 0.017), 2.10, 0), Vector3(0.035, 0.055, length - 0.7), silver)

	# Destination boards and route-number panels (runtime text is added by equipment script).
	box(root, "Front_LED_Bezel", Vector3(0, 3.25, front_z - 0.10), Vector3(1.55, 0.25, 0.045), dark)
	box(root, "Front_LED_Glass", Vector3(0, 3.25, front_z - 0.13), Vector3(1.40, 0.15, 0.02), mat(Color("#142a24"), 0.0, 0.2))
	box(root, "Side_Route_Board_Bezel", Vector3(width * 0.5 + 0.029, 3.12, -0.2), Vector3(0.05, 0.26, 1.15), dark)
	box(root, "Side_Route_Board_Glass", Vector3(width * 0.5 + 0.060, 3.12, -0.2), Vector3(0.018, 0.17, 0.98), mat(Color("#172c24")))
	box(root, "Rear_Route_Board", Vector3(0, 3.02, rear_z + 0.07), Vector3(0.85, 0.20, 0.035), dark)

	# Fleet-number plaques on both sides; values are supplied by the selected record.
	var fleet := str(record.get("fleet_number", record.get("display_number", "")))
	if fleet.is_empty():
		fleet = "BAKU"
	for side in [-1.0, 1.0]:
		var plate := Label3D.new()
		plate.name = "Fleet_Number_Plate"
		plate.text = fleet
		plate.font_size = 28
		plate.pixel_size = 0.0018
		plate.modulate = Color("#17242b")
		plate.outline_size = 4
		plate.position = Vector3(side * (width * 0.5 + 0.09), 1.93, -half + 2.0)
		plate.rotation.y = PI * 0.5 if side > 0.0 else -PI * 0.5
		root.add_child(plate)

	# Driver console, steering wheel and front seats visible through glazing.
	box(root, "Driver_Dashboard", Vector3(-0.72, 1.78, -half + 1.15), Vector3(1.02, 0.34, 0.82), dark)
	var steering_ring_mesh := TorusMesh.new()
	steering_ring_mesh.inner_radius = 0.215
	steering_ring_mesh.outer_radius = 0.265
	steering_ring_mesh.rings = 32
	steering_ring_mesh.ring_segments = 12
	var steering_ring := MeshInstance3D.new()
	steering_ring.name = "Steering_Wheel"
	steering_ring.mesh = steering_ring_mesh
	steering_ring.material_override = silver
	steering_ring.position = Vector3(-0.88, 2.03, -half + 1.08)
	steering_ring.rotation.z = PI * 0.5
	root.add_child(steering_ring)
	cylinder(root, "Steering_Column", Vector3(-0.88, 1.90, -half + 1.24), 0.055, 0.34, dark)
	box(root, "Instrument_Cluster", Vector3(-0.72, 2.05, -half + 0.72), Vector3(0.72, 0.18, 0.20), dark)
	box(root, "Driver_Seat_Base", Vector3(-0.85, 1.52, -half + 1.62), Vector3(0.52, 0.22, 0.48), dark)
	box(root, "Driver_Seat_Back", Vector3(-0.85, 1.92, -half + 1.80), Vector3(0.52, 0.62, 0.16), mat(Color("#273f50")))
	box(root, "Fare_Validator_Pole", Vector3(0.72, 1.90, -half + 1.95), Vector3(0.07, 1.15, 0.07), silver)
	box(root, "Fare_Validator", Vector3(0.72, 2.40, -half + 1.95), Vector3(0.18, 0.28, 0.12), mat(Color("#182328")))
	box(root, "Validator_Screen", Vector3(0.72, 2.42, -half + 1.88), Vector3(0.12, 0.12, 0.018), mat(Color("#38b9a4")))

	# Electric roof details differ from the CNG tank silhouette.
	if electric:
		box(root, "Electric_Roof_HVAC_Front", Vector3(0, 3.49, -half + 2.0), Vector3(1.32, 0.18, 1.35), dark)
		box(root, "Electric_Roof_HVAC_Rear", Vector3(0, 3.49, half - 1.6), Vector3(1.15, 0.16, 1.05), dark)
	else:
		box(root, "Roof_Service_Hatch", Vector3(0, 3.49, 0), Vector3(0.95, 0.07, 1.4), dark)

	# Model-specific side accent strips.
	if id.contains("b10"):
		box(root, "B10_Blue_Lower_Accent", Vector3(width * 0.5 + 0.035, 1.22, 0), Vector3(0.035, 0.13, length - 1.0), accent)
	elif id.contains("b12"):
		box(root, "B12_Blue_Lower_Accent", Vector3(1.31, 1.22, 0), Vector3(0.035, 0.17, length - 1.0), accent)
	elif id.contains("b18"):
		box(root, "B18_Articulated_Accent", Vector3(1.31, 1.22, 0), Vector3(0.035, 0.16, length - 1.0), accent)
	elif id.contains("procity"):
		box(root, "Procity_Lower_Accent", Vector3(1.31, 1.22, 0), Vector3(0.035, 0.12, length - 1.0), silver)
