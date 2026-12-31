extends Node3D

const BUS_FACTORY := preload("res://scripts/bus_model_factory.gd")
const DEFAULT_BUS_LENGTH := 12.0
const BUS_WIDTH := 2.55

var bus: CharacterBody3D
var bus_model: Node3D
var cam: Camera3D
var camera_mode := 0
var speed := 0.0
var doors_open := false
var route := "5"
var throttle_touch := false
var brake_touch := false
var left_touch := false
var right_touch := false
var speed_label: Label
var info_label: Label
var equipment: Node3D
var fleet_records: Array[Dictionary] = []
var fleet_index := -1
var fleet_label: Label
var model_records: Array[Dictionary] = []
var model_index := -1
var current_bus_length := DEFAULT_BUS_LENGTH
var camera_initialized := false

func _ready() -> void:
	_load_fleet_registry()
	_load_model_catalog()
	build_world()
	build_bus()
	build_camera()
	build_ui()
	_update_fleet_label()

func box(parent: Node3D, pos: Vector3, size: Vector3, color: Color, solid := false) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.85
	var visual := MeshInstance3D.new()
	visual.mesh = mesh
	visual.material_override = mat
	visual.position = pos
	parent.add_child(visual)
	if solid:
		var body := StaticBody3D.new()
		var col := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		col.shape = shape
		body.position = pos
		body.add_child(col)
		parent.add_child(body)

func build_world() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color("#24486b")
	sky_material.sky_horizon_color = Color("#b8cbd7")
	sky_material.ground_bottom_color = Color("#26343b")
	sky_material.ground_horizon_color = Color("#87979c")
	sky_material.sun_angle_max = 18.0
	sky.sky_material = sky_material
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#a9bacb")
	env.ambient_light_energy = 0.9
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.05
	env.tonemap_white = 6.0
	env.fog_enabled = true
	env.fog_light_color = Color("#aebfca")
	env.fog_density = 0.0018
	env.glow_enabled = true
	env.glow_intensity = 0.35
	env.glow_strength = 0.65
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sun.directional_shadow_max_distance = 120.0
	sun.light_energy = 1.25
	add_child(sun)

	box(self, Vector3(0, -0.4, 0), Vector3(180, 0.5, 180), Color(0.24, 0.25, 0.24), true)
	box(self, Vector3(0, -0.08, 0), Vector3(18, 0.12, 180), Color(0.09, 0.10, 0.11))
	for z in range(-84, 90, 12):
		box(self, Vector3(-0.15, 0.0, z), Vector3(0.10, 0.025, 5.2), Color("#f1d88b"))
		box(self, Vector3(0.15, 0.0, z), Vector3(0.10, 0.025, 5.2), Color("#f1d88b"))
	for x in [-6.2, 6.2]:
		for z in range(-84, 90, 10):
			box(self, Vector3(x, 0.0, z), Vector3(0.10, 0.022, 4.2), Color("#e8e9e6"))
	for x in [-8.8, 8.8]:
		box(self, Vector3(x, 0.02, 0), Vector3(0.2, 0.04, 180), Color("#f2eee2"))
	box(self, Vector3(-12, 0, 0), Vector3(6, 0.18, 180), Color(0.42, 0.42, 0.39), true)
	box(self, Vector3(12, 0, 0), Vector3(6, 0.18, 180), Color(0.42, 0.42, 0.39), true)

	var rng := RandomNumberGenerator.new()
	rng.seed = 20261231
	for side in [-1, 1]:
		for i in range(13):
			var z := -78.0 + float(i) * 13.0
			var w := rng.randf_range(7.0, 12.0)
			var d := rng.randf_range(8.0, 12.0)
			var h := rng.randf_range(10.0, 29.0)
			var x := float(side) * rng.randf_range(20.0, 28.0)
			var tint := Color(0.68, 0.65, 0.59).lerp(Color(0.48, 0.55, 0.60), rng.randf())
			box(self, Vector3(x, h * 0.5, z), Vector3(w, h, d), tint, true)
			for row in range(1, int(h / 2.7)):
				for col in range(2):
					var wx := x - w * 0.25 + float(col) * w * 0.5
					var wy := float(row) * 2.5
					box(self, Vector3(wx, wy, z + d * 0.501), Vector3(w * 0.34, 1.15, 0.035), Color(0.15, 0.25, 0.31))
					box(self, Vector3(wx, wy, z - d * 0.501), Vector3(w * 0.34, 1.15, 0.035), Color(0.15, 0.25, 0.31))

	# Raised sidewalks, curb stones and street furniture.
	for side in [-1.0, 1.0]:
		box(self, Vector3(side * 11.4, -0.02, 0), Vector3(5.0, 0.28, 180), Color("#777b7c"), true)
		box(self, Vector3(side * 8.95, 0.08, 0), Vector3(0.34, 0.42, 180), Color("#c4c2b9"), true)
		for tile_z in range(-84, 90, 6):
			box(self, Vector3(side * 11.4, 0.125, tile_z), Vector3(4.9, 0.018, 0.055), Color("#929493"))
		for lamp_z in range(-72, 84, 28):
			var pole := MeshInstance3D.new()
			var pole_mesh := CylinderMesh.new()
			pole_mesh.top_radius = 0.055
			pole_mesh.bottom_radius = 0.09
			pole_mesh.height = 6.2
			pole.mesh = pole_mesh
			var pole_mat := StandardMaterial3D.new()
			pole_mat.albedo_color = Color("#30383d")
			pole.material_override = pole_mat
			pole.position = Vector3(side * 9.8, 3.1, lamp_z)
			add_child(pole)
			box(self, Vector3(side * 9.35, 6.12, lamp_z), Vector3(0.95, 0.09, 0.12), Color("#30383d"))
			var lamp_node := MeshInstance3D.new()
			var lamp_mesh := SphereMesh.new()
			lamp_mesh.radius = 0.13
			lamp_mesh.height = 0.26
			lamp_node.mesh = lamp_mesh
			var lamp_mat := StandardMaterial3D.new()
			lamp_mat.albedo_color = Color("#fff1c8")
			lamp_mat.emission_enabled = true
			lamp_mat.emission = Color("#ffdca0")
			lamp_mat.emission_energy_multiplier = 0.7
			lamp_node.material_override = lamp_mat
			lamp_node.position = Vector3(side * 8.9, 6.05, lamp_z)
			add_child(lamp_node)
		for tree_z in range(-62, 78, 35):
			var trunk := MeshInstance3D.new()
			var trunk_mesh := CylinderMesh.new()
			trunk_mesh.top_radius = 0.16
			trunk_mesh.bottom_radius = 0.22
			trunk_mesh.height = 2.0
			trunk.mesh = trunk_mesh
			var trunk_mat := StandardMaterial3D.new()
			trunk_mat.albedo_color = Color("#594a3b")
			trunk.material_override = trunk_mat
			trunk.position = Vector3(side * 13.2, 1.0, tree_z)
			add_child(trunk)
			var crown := MeshInstance3D.new()
			var crown_mesh := SphereMesh.new()
			crown_mesh.radius = 1.55
			crown_mesh.height = 3.1
			crown.mesh = crown_mesh
			var leaf_mat := StandardMaterial3D.new()
			leaf_mat.albedo_color = Color("#456d50")
			leaf_mat.roughness = 0.95
			crown.material_override = leaf_mat
			crown.position = Vector3(side * 13.2, 3.0, tree_z)
			add_child(crown)
	# Stop platform and shelter.
	box(self, Vector3(-12.4, 0.18, -22), Vector3(5.2, 0.35, 7), Color(0.30, 0.31, 0.31), true)
	box(self, Vector3(-12.4, 2.35, -22), Vector3(5.1, 0.12, 6.4), Color(0.12, 0.18, 0.22))
	for z in [-24.8, -19.2]:
		box(self, Vector3(-14.7, 1.2, z), Vector3(0.12, 2.2, 0.12), Color(0.12, 0.14, 0.16))

func build_bus() -> void:
	bus = CharacterBody3D.new()
	bus.name = "PlayerBus"
	bus.position = Vector3(-3.2, -0.16, 28)
	bus.rotation.y = PI
	add_child(bus)
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(BUS_WIDTH, 3.2, DEFAULT_BUS_LENGTH)
	col.name = "BusCollision"
	col.shape = shape
	col.position.y = 1.75
	bus.add_child(col)
	bus_model = Node3D.new()
	bus_model.name = "SelectedBusModel"
	bus.add_child(bus_model)
	if not model_records.is_empty():
		if model_index < 0:
			model_index = 0
		_rebuild_bus_model(model_records[model_index])
	else:
		var warning := Label3D.new()
		warning.text = "NO BUS MODEL DATA"
		warning.position.y = 4.0
		bus_model.add_child(warning)

	equipment = Node3D.new()
	equipment.name = "BakuBusEquipment"
	equipment.set_script(load("res://scripts/bus_equipment.gd"))
	bus.add_child(equipment)
	equipment.call("set_route", str(route), "28 MAY")

func _load_fleet_registry() -> void:
	_load_registry_file("res://data/baku_fleet_registry_seed.json")
	_load_registry_file("res://data/xaliq_faiqoglu_fleet_seed.json")

func _load_registry_file(path: String) -> void:
	if not FileAccess.file_exists(path):
		return
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not (parsed is Dictionary):
		return
	var rows = parsed.get("vehicles", [])
	if not (rows is Array):
		return
	for row in rows:
		if row is Dictionary and not str(row.get("fleet_number", "")).is_empty():
			fleet_records.append(row)

func _load_model_catalog() -> void:
	var path := "res://data/baku_bus_model_catalog.json"
	if not FileAccess.file_exists(path):
		return
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not (parsed is Dictionary):
		return
	var rows = parsed.get("models", [])
	if not (rows is Array):
		return
	for row in rows:
		if row is Dictionary and not str(row.get("name", "")).is_empty():
			model_records.append(row)

func cycle_model_catalog() -> void:
	if model_records.is_empty():
		fleet_label.text = "MODEL CATALOG UNAVAILABLE"
		return
	model_index = (model_index + 1) % model_records.size()
	_update_model_label()

func _rebuild_bus_model(record: Dictionary) -> void:
	if not is_instance_valid(bus_model):
		return
	for child in bus_model.get_children():
		child.queue_free()
	bus_model.add_child(BUS_FACTORY.create_bus(record))
	var id := str(record.get("id", "")).to_lower()
	var length := 12.0
	if id.contains("b18") or (id.contains("procity") and id.contains("18")) or id.contains("kent_c_1875"):
		length = 18.0
	elif id.contains("neocity"):
		length = 9.0
	elif id.contains("bs090") or id.contains("citibus") or id.contains("b10") or id.contains("zk6890"):
		length = 10.5
	var recorded_length = record.get("length_m", null)
	if recorded_length is int or recorded_length is float:
		length = float(recorded_length)
	current_bus_length = length
	var collision := bus.get_node_or_null("BusCollision") as CollisionShape3D
	if collision != null and collision.shape is BoxShape3D:
		(collision.shape as BoxShape3D).size = Vector3(BUS_WIDTH, 3.2, length)
	if is_instance_valid(cam):
		update_camera(1.0)

func _update_model_label() -> void:
	if not is_instance_valid(fleet_label) or model_records.is_empty():
		return
	if model_index < 0:
		model_index = 0
	var record: Dictionary = model_records[model_index]
	var length_value = record.get("length_m", null)
	var length_text := "unknown" if length_value == null else "%s m" % str(length_value)
	var fuel := str(record.get("fuel", "unknown"))
	var status := str(record.get("status", "unverified"))
	var capacity_value = record.get("capacity", null)
	var capacity_text := "unknown" if capacity_value == null else str(capacity_value)
	var operators = record.get("operator_context", [])
	var operator_text := ", ".join(operators) if operators is Array else str(operators)
	fleet_label.text = "%s\nLength: %s | Fuel: %s\nCapacity: %s | Status: %s\n3D: PROCEDURAL PREVIEW | %s" % [str(record.get("name", "Unknown")), length_text, fuel, capacity_text, status, operator_text]
	_rebuild_bus_model(record)

func cycle_fleet_record() -> void:
	if fleet_records.is_empty():
		fleet_label.text = "NO VERIFIED FLEET RECORDS"
		return
	fleet_index = (fleet_index + 1) % fleet_records.size()
	_update_fleet_label()

func _update_fleet_label() -> void:
	if not is_instance_valid(fleet_label):
		return
	if fleet_records.is_empty():
		fleet_label.text = "FLEET DATA UNAVAILABLE"
		return
	if fleet_index < 0:
		fleet_index = 0
	var record: Dictionary = fleet_records[fleet_index]
	var fleet_no := str(record.get("display_number", record.get("fleet_number", "—")))
	var raw_plate = record.get("registration_plate", null)
	var plate := "NOT LISTED" if raw_plate == null else str(raw_plate)
	if plate.is_empty():
		plate = "NOT LISTED"
	var model := str(record.get("model", "Unknown model"))
	var operator := str(record.get("operator", "Unknown operator"))
	fleet_label.text = "%s | %s\n%s\n%s\n3D MODEL: SELECTED PREVIEW" % [fleet_no, plate, model, operator]
func build_camera() -> void:
	cam = Camera3D.new()
	cam.name = "GameplayCamera"
	cam.current = true
	cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	cam.fov = 68.0
	cam.near = 0.08
	cam.far = 450.0
	add_child(cam)
	camera_initialized = false
	update_camera(1.0)

func update_camera(delta: float) -> void:
	if not is_instance_valid(bus) or not is_instance_valid(cam):
		return
	var desired: Vector3
	var target := bus.global_position + Vector3(0, 1.75, 0)
	if camera_mode == 0:
		# Wide three-quarter view: the complete bus stays in frame.
		desired = bus.global_transform * Vector3(-maxf(8.5, current_bus_length * 0.58), 5.2, current_bus_length * 0.82)
		target = bus.global_position + Vector3(0, 1.85, 0)
		cam.fov = 72.0
	elif camera_mode == 1:
		# Driver cockpit camera, aligned with the actual steering position.
		desired = bus.global_transform * Vector3(-0.88, 2.28, -current_bus_length * 0.34)
		target = bus.global_transform * Vector3(-0.88, 2.18, -current_bus_length * 0.34 - 12.0)
		cam.fov = 82.0
	elif camera_mode == 2:
		desired = bus.global_transform * Vector3(maxf(8.5, current_bus_length * 0.58), 4.8, -current_bus_length * 0.62)
		target = bus.global_position + Vector3(0, 1.8, 0)
		cam.fov = 72.0
	else:
		desired = bus.global_transform * Vector3(0, 3.0, current_bus_length * 1.25)
		target = bus.global_position + Vector3(1.0, 1.7, 0)
		cam.fov = 68.0
	if not camera_initialized:
		cam.global_position = desired
		camera_initialized = true
	else:
		cam.global_position = cam.global_position.lerp(desired, 1.0 - exp(-7.0 * maxf(delta, 0.016)))
	cam.look_at(target, Vector3.UP)

func build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(root)
	var panel := PanelContainer.new()
	panel.position = Vector2(18, 18)
	panel.custom_minimum_size = Vector2(320, 168)
	root.add_child(panel)
	var vbox := VBoxContainer.new()
	panel.add_child(vbox)
	speed_label = Label.new()
	speed_label.text = "0 km/h"
	speed_label.add_theme_font_size_override("font_size", 28)
	vbox.add_child(speed_label)
	info_label = Label.new()
	info_label.text = "D  |  ROUTE 5 → 28 MAY"
	vbox.add_child(info_label)
	fleet_label = Label.new()
	fleet_label.text = "FLEET CATALOG LOADING..."
	fleet_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	fleet_label.add_theme_font_size_override("font_size", 13)
	vbox.add_child(fleet_label)
	add_button(root, "CAMERA", Vector2(-150, 18), Vector2(132, 52), cycle_camera)
	add_button(root, "DOORS", Vector2(-150, 80), Vector2(132, 52), toggle_doors)
	add_button(root, "ROUTE", Vector2(-150, 142), Vector2(132, 52), change_route)
	add_button(root, "FLEET", Vector2(-150, 204), Vector2(132, 52), cycle_fleet_record)
	add_button(root, "MODELS", Vector2(-150, 266), Vector2(132, 52), cycle_model_catalog)
	add_hold(root, "▲ ACCEL", Vector2(-170, -164), Vector2(150, 68), "accel")
	add_hold(root, "▼ BRAKE", Vector2(-170, -86), Vector2(150, 68), "brake")
	add_hold(root, "◀", Vector2(18, -104), Vector2(82, 68), "left")
	add_hold(root, "▶", Vector2(110, -104), Vector2(82, 68), "right")

func add_button(root: Control, caption: String, offset: Vector2, size: Vector2, action: Callable) -> void:
	var b := Button.new()
	b.text = caption
	b.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	b.position = offset
	b.size = size
	b.add_theme_font_size_override("font_size", 17)
	b.pressed.connect(action)
	root.add_child(b)

func add_hold(root: Control, caption: String, offset: Vector2, size: Vector2, action: String) -> void:
	var b := Button.new()
	b.text = caption
	b.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	b.position = offset
	b.size = size
	b.add_theme_font_size_override("font_size", 18)
	b.button_down.connect(func(): set_touch(action, true))
	b.button_up.connect(func(): set_touch(action, false))
	root.add_child(b)

func set_touch(action: String, pressed: bool) -> void:
	match action:
		"accel": throttle_touch = pressed
		"brake": brake_touch = pressed
		"left": left_touch = pressed
		"right": right_touch = pressed

func cycle_camera() -> void:
	camera_mode = (camera_mode + 1) % 4

func toggle_doors() -> void:
	if abs(speed) < 1.0:
		doors_open = not doors_open
		info_label.text = "DOORS OPEN" if doors_open else "D  |  ROUTE %s" % route

func change_route() -> void:
	if is_instance_valid(equipment):
		equipment.call("next_route")
		route = str(equipment.get("route_code"))
	info_label.text = "D  |  ROUTE %s" % route

func _physics_process(delta: float) -> void:
	var accel := throttle_touch or Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)
	var braking := brake_touch or Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)
	var left := left_touch or Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)
	var right := right_touch or Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)
	var forward_speed := -bus.velocity.dot(bus.global_transform.basis.z)
	if accel and not doors_open:
		forward_speed = move_toward(forward_speed, 16.5, 3.1 * delta)
	else:
		forward_speed = move_toward(forward_speed, 0.0, 0.32 * delta)
	if braking or doors_open:
		forward_speed = move_toward(forward_speed, 0.0, 11.0 * delta)
	var steer := float(right) - float(left)
	if abs(forward_speed) > 0.15:
		bus.rotate_y(-steer * 0.42 * delta * clamp(abs(forward_speed) / 5.0, 0.0, 1.0) * sign(forward_speed))
	var forward := -bus.global_transform.basis.z
	bus.velocity.x = forward.x * forward_speed
	bus.velocity.z = forward.z * forward_speed
	bus.velocity.y -= 18.0 * delta
	bus.move_and_slide()
	speed = abs(forward_speed) * 3.6
	speed_label.text = "%d km/h" % roundi(speed)
	update_camera(delta)
