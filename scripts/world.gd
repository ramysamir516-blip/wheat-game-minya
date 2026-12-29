extends Node3D

const PlayerController = preload("res://scripts/player.gd")

func _ready() -> void:
	_setup_controls()
	_build_environment()
	_build_ground()
	_build_village()
	_build_wheat_field()
	_spawn_player()
	_build_hud()

func _setup_controls() -> void:
	_add_key_action("move_forward", KEY_W)
	_add_key_action("move_forward", KEY_UP)
	_add_key_action("move_back", KEY_S)
	_add_key_action("move_back", KEY_DOWN)
	_add_key_action("move_left", KEY_A)
	_add_key_action("move_left", KEY_LEFT)
	_add_key_action("move_right", KEY_D)
	_add_key_action("move_right", KEY_RIGHT)
	_add_key_action("run", KEY_SHIFT)

func _add_key_action(action: String, key: Key) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	var event := InputEventKey.new()
	event.physical_keycode = key
	InputMap.action_add_event(action, event)

func _build_environment() -> void:
	var world_env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	sky.sky_material = ProceduralSkyMaterial.new()
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.78, 0.83, 0.78)
	environment.ambient_light_energy = 0.7
	world_env.environment = environment
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -28, 0)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	add_child(sun)

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 1.0
	return material

func _add_box(parent: Node3D, box_name: String, position: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.name = box_name
	var mesh := BoxMesh.new()
	mesh.size = size
	item.mesh = mesh
	item.position = position
	item.material_override = _material(color)
	parent.add_child(item)
	return item

func _build_ground() -> void:
	var ground_body := StaticBody3D.new()
	ground_body.name = "الأرض القابلة للمشي"
	var ground_shape := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(180, 0.2, 180)
	ground_shape.shape = shape
	ground_shape.position.y = -0.1
	ground_body.add_child(ground_shape)
	add_child(ground_body)

	var ground := MeshInstance3D.new()
	ground.name = "أرض القرية"
	var plane := PlaneMesh.new()
	plane.size = Vector2(180, 180)
	ground.mesh = plane
	ground.position.y = -0.12
	ground.material_override = _material(Color(0.36, 0.48, 0.22))
	add_child(ground)
	_add_box(self, "الطريق الزراعي", Vector3(0, -0.02, 5), Vector3(7, 0.08, 150), Color(0.48, 0.36, 0.22))

func _build_village() -> void:
	var positions := [Vector3(-12, 0, -12), Vector3(13, 0, -18), Vector3(-16, 0, 12)]
	for i in range(positions.size()):
		var p: Vector3 = positions[i]
		_add_box(self, "بيت ريفي %d" % (i + 1), p + Vector3(0, 1.5, 0), Vector3(6, 3, 5), Color(0.72, 0.61, 0.43))
		_add_box(self, "سطح البيت %d" % (i + 1), p + Vector3(0, 3.35, 0), Vector3(6.5, 0.45, 5.5), Color(0.42, 0.25, 0.16))
		_add_box(self, "باب البيت %d" % (i + 1), p + Vector3(0, 0.85, 2.53), Vector3(1.1, 1.7, 0.08), Color(0.25, 0.13, 0.07))

func _build_wheat_field() -> void:
	var field := _add_box(self, "فدان القمح", Vector3(0, -0.02, -34), Vector3(48, 0.12, 38), Color(0.31, 0.43, 0.16))
	field.cast_shadow = false
	var stem_material := _material(Color(0.36, 0.56, 0.18))
	var ear_material := _material(Color(0.78, 0.62, 0.22))

	for row in range(15):
		for col in range(34):
			var x := -22.0 + float(col) * 1.3
			var z := -50.0 + float(row) * 2.0
			var stalk := MeshInstance3D.new()
			var stem := CylinderMesh.new()
			stem.top_radius = 0.025
			stem.bottom_radius = 0.035
			stem.height = 0.85
			stalk.mesh = stem
			stalk.position = Vector3(x, 0.43, z)
			stalk.material_override = stem_material
			add_child(stalk)

			var ear := MeshInstance3D.new()
			var ear_mesh := SphereMesh.new()
			ear_mesh.radius = 0.09
			ear_mesh.height = 0.28
			ear.mesh = ear_mesh
			ear.position = Vector3(x, 0.93, z)
			ear.material_override = ear_material
			add_child(ear)

func _spawn_player() -> void:
	var player := PlayerController.new()
	player.position = Vector3(0, 0.1, 8)
	add_child(player)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "واجهة اللعبة"
	add_child(layer)
	var label := Label.new()
	label.text = "قرية بردنوها  |  رضا\nW A S D أو الأسهم: حركة   Shift: جري\nاضغط زر الفأرة الأيمن واسحب لتحريك الكاميرا   عجلة الفأرة: تقريب وإبعاد"
	label.position = Vector2(18, 18)
	label.add_theme_font_size_override("font_size", 18)
	label.add_theme_color_override("font_color", Color(1, 1, 1))
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
	label.add_theme_constant_override("shadow_offset_x", 2)
	label.add_theme_constant_override("shadow_offset_y", 2)
	layer.add_child(label)
