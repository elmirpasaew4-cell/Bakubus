extends Node3D
## Visual and interaction prototype for BakuBus route displays and the BakıKART validator.
## Geometry is a game-ready approximation; it is not claimed to be a scanned factory model.

var route_code := "5"
var destination := "28 MAY"
var route_codes: Array[String] = []
var validator_label: Label3D
var second_validator: Node3D
var second_validator_label: Label3D
var validator_screen: MeshInstance3D
var validator_material: StandardMaterial3D
var status_timer := 0.0

func _ready() -> void:
	_load_routes()
	_build_destination_displays()
	_build_validator()

func _process(delta: float) -> void:
	if status_timer > 0.0:
		status_timer -= delta
		if status_timer <= 0.0:
			_set_validator_state("READY", Color(0.08, 0.20, 0.13))

func _load_routes() -> void:
	var path := "res://data/ayna_route_codes_2026-12-31.json"
	if not FileAccess.file_exists(path):
		return
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
	if parsed is Dictionary and parsed.has("route_codes"):
		for code in parsed["route_codes"]:
			route_codes.append(str(code))

func set_route(code: String, target: String = "") -> void:
	route_code = code
	if not target.is_empty():
		destination = target.to_upper()
	_update_sign_text()
	_sync_second_validator()

func next_route() -> void:
	if route_codes.is_empty():
		return
	var idx := route_codes.find(route_code)
	idx = (idx + 1) % route_codes.size()
	set_route(route_codes[idx])

func tap_validator() -> void:
	_set_validator_state("ÖDƏNİŞ QƏBUL EDİLDİ", Color(0.04, 0.28, 0.12))
	status_timer = 1.8

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
		tap_validator()

func _make_board(parent: Node3D, pos: Vector3, size: Vector3, rotation: Vector3, label_pos: Vector3, label_rotation: Vector3) -> Label3D:
	var board := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.012, 0.018, 0.022)
	mat.roughness = 0.42
	board.mesh = mesh
	board.material_override = mat
	board.position = pos
	board.rotation_degrees = rotation
	parent.add_child(board)
	var label := Label3D.new()
	label.text = route_code + "  " + destination
	label.position = label_pos
	label.rotation_degrees = label_rotation
	label.font_size = 64
	label.pixel_size = 0.003
	label.modulate = Color(1.0, 0.58, 0.16)
	label.outline_size = 8
	label.no_depth_test = true
	parent.add_child(label)
	return label

func _build_destination_displays() -> void:
	# Approximate mounting positions pending final fit to the licensed BYD/BMC meshes.
	_make_board(self, Vector3(0, 2.95, -6.02), Vector3(2.35, 0.34, 0.08), Vector3.ZERO, Vector3(0, 2.95, -5.96), Vector3.ZERO)
	_make_board(self, Vector3(1.32, 2.88, -1.8), Vector3(1.45, 0.30, 0.07), Vector3(0, 90, 0), Vector3(1.27, 2.88, -1.8), Vector3(0, 90, 0))
	_make_board(self, Vector3(0, 2.82, 6.02), Vector3(1.20, 0.28, 0.08), Vector3.ZERO, Vector3(0, 2.82, 5.96), Vector3(0, 180, 0))

func _update_sign_text() -> void:
	for child in get_children():
		if child is Label3D and child != validator_label:
			child.text = route_code + "  " + destination

func _build_validator() -> void:
	var housing := MeshInstance3D.new()
	var body := BoxMesh.new()
	body.size = Vector3(0.20, 0.34, 0.12)
	var shell := StandardMaterial3D.new()
	shell.albedo_color = Color(0.035, 0.045, 0.052)
	shell.roughness = 0.38
	housing.mesh = body
	housing.material_override = shell
	housing.position = Vector3(0.72, 1.45, -0.8)
	add_child(housing)

	validator_material = StandardMaterial3D.new()
	validator_material.albedo_color = Color(0.08, 0.20, 0.13)
	validator_material.emission_enabled = true
	validator_material.emission = Color(0.03, 0.32, 0.12)
	validator_material.emission_energy_multiplier = 0.6
	validator_screen = MeshInstance3D.new()
	var screen_mesh := BoxMesh.new()
	screen_mesh.size = Vector3(0.15, 0.10, 0.012)
	validator_screen.mesh = screen_mesh
	validator_screen.material_override = validator_material
	validator_screen.position = Vector3(0.72, 1.52, -0.733)
	add_child(validator_screen)

	validator_label = Label3D.new()
	validator_label.text = "READY"
	validator_label.font_size = 32
	validator_label.pixel_size = 0.0013
	validator_label.modulate = Color(0.50, 1.0, 0.68)
	validator_label.position = Vector3(0.72, 1.52, -0.724)
	validator_label.no_depth_test = true
	add_child(validator_label)
	_build_second_validator()
	_sync_second_validator()

func _build_second_validator() -> void:
	second_validator = Node3D.new()
	second_validator.name = "Validator_M2_SecondUnit"
	second_validator.position = Vector3(-0.72, 1.45, 1.2)
	add_child(second_validator)
	var housing := MeshInstance3D.new()
	var body := BoxMesh.new()
	body.size = Vector3(0.20, 0.34, 0.12)
	var shell := StandardMaterial3D.new()
	shell.albedo_color = Color(0.035, 0.045, 0.052)
	shell.roughness = 0.38
	housing.mesh = body
	housing.material_override = shell
	second_validator.add_child(housing)
	var screen := MeshInstance3D.new()
	var screen_mesh := BoxMesh.new()
	screen_mesh.size = Vector3(0.15, 0.10, 0.012)
	var screen_mat := StandardMaterial3D.new()
	screen_mat.albedo_color = Color(0.08, 0.20, 0.13)
	screen_mat.emission_enabled = true
	screen_mat.emission = Color(0.03, 0.32, 0.12)
	screen_mat.emission_energy_multiplier = 0.6
	screen.mesh = screen_mesh
	screen.material_override = screen_mat
	screen.position = Vector3(0, 0.07, 0.067)
	second_validator.add_child(screen)
	second_validator_label = Label3D.new()
	second_validator_label.text = "READY"
	second_validator_label.font_size = 32
	second_validator_label.pixel_size = 0.0013
	second_validator_label.modulate = Color(0.50, 1.0, 0.68)
	second_validator_label.position = Vector3(0, 0.07, 0.076)
	second_validator_label.no_depth_test = true
	second_validator.add_child(second_validator_label)

func _sync_second_validator() -> void:
	if is_instance_valid(second_validator):
		second_validator.visible = route_code == "M1" or route_code == "M2"

func _set_validator_state(message: String, color: Color) -> void:
	if validator_label == null:
		return
	validator_label.text = message
	validator_material.albedo_color = color
	validator_material.emission = color * 1.4
	if is_instance_valid(second_validator_label) and (route_code == "M1" or route_code == "M2"):
		second_validator_label.text = message
