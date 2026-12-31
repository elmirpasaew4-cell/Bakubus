extends Node3D

const BUS_SCENE := "res://assets/generic_city_bus.glb"
const BUS_LENGTH := 12.135
const BUS_WIDTH := 2.586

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

func _ready() -> void:
	build_world()
	build_bus()
	build_camera()
	build_ui()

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
	env.sky = Sky.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.72, 0.78, 0.86)
	env.ambient_light_energy = 0.8
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.shadow_enabled = true
	sun.light_energy = 1.1
	add_child(sun)

	box(self, Vector3(0, -0.4, 0), Vector3(180, 0.5, 180), Color(0.24, 0.25, 0.24), true)
	box(self, Vector3(0, -0.08, 0), Vector3(18, 0.12, 180), Color(0.09, 0.10, 0.11))
	for z in range(-84, 90, 12):
		box(self, Vector3(0, 0.0, z), Vector3(0.16, 0.025, 5.0), Color(0.88, 0.86, 0.77))
	for x in [-8.8, 8.8]:
		box(self, Vector3(x, 0.02, 0), Vector3(0.2, 0.04, 180), Color(0.88, 0.82, 0.58))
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
	# Stop platform and shelter.
	box(self, Vector3(-12.4, 0.18, -22), Vector3(5.2, 0.35, 7), Color(0.30, 0.31, 0.31), true)
	box(self, Vector3(-12.4, 2.35, -22), Vector3(5.1, 0.12, 6.4), Color(0.12, 0.18, 0.22))
	for z in [-24.8, -19.2]:
		box(self, Vector3(-14.7, 1.2, z), Vector3(0.12, 2.2, 0.12), Color(0.12, 0.14, 0.16))

func build_bus() -> void:
	bus = CharacterBody3D.new()
	bus.name = "PlayerBus"
	bus.position = Vector3(0, 0.35, 28)
	bus.rotation.y = PI
	add_child(bus)
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(BUS_WIDTH, 3.2, BUS_LENGTH)
	col.shape = shape
	col.position.y = 1.6
	bus.add_child(col)
	bus_model = Node3D.new()
	bus_model.name = "ImportedBusModel"
	bus.add_child(bus_model)
	if ResourceLoader.exists(BUS_SCENE):
		var packed = load(BUS_SCENE)
		if packed is PackedScene:
			bus_model.add_child(packed.instantiate())
	else:
		var warning := Label3D.new()
		warning.text = "MODEL DOWNLOAD FAILED"
		warning.position.y = 4.0
		bus_model.add_child(warning)

	equipment = Node3D.new()
	equipment.name = "BakuBusEquipment"
	equipment.set_script(load("res://scripts/bus_equipment.gd"))
	bus.add_child(equipment)
	equipment.call("set_route", str(route), "28 MAY")

func build_camera() -> void:
	cam = Camera3D.new()
	cam.current = true
	cam.fov = 72
	add_child(cam)
	update_camera(1.0)

func update_camera(delta: float) -> void:
	var desired: Vector3
	if camera_mode == 0:
		desired = bus.global_transform * Vector3(0, 5.5, 11.5)
		cam.fov = 72
	elif camera_mode == 1:
		desired = bus.global_transform * Vector3(0, 2.5, -3.8)
		cam.fov = 82
	else:
		desired = bus.global_transform * Vector3(8.5, 4.0, 2.0)
		cam.fov = 70
	cam.global_position = cam.global_position.lerp(desired, 1.0 - exp(-5.0 * delta))
	cam.look_at(bus.global_position + Vector3(0, 1.8, 0), Vector3.UP)

func build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(root)
	var panel := PanelContainer.new()
	panel.position = Vector2(18, 18)
	panel.custom_minimum_size = Vector2(280, 105)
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
	add_button(root, "CAMERA", Vector2(-150, 18), Vector2(132, 52), cycle_camera)
	add_button(root, "DOORS", Vector2(-150, 80), Vector2(132, 52), toggle_doors)
	add_button(root, "ROUTE", Vector2(-150, 142), Vector2(132, 52), change_route)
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
	camera_mode = (camera_mode + 1) % 3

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
