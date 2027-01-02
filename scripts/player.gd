extends CharacterBody3D

@export var walk_speed: float = 5.0
@export var run_speed: float = 8.0
@export var acceleration: float = 18.0
@export var mouse_sensitivity: float = 0.0025
@export var camera_distance: float = 6.0

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var camera_pivot: Node3D
var camera_arm: SpringArm3D
var camera: Camera3D
var pitch: float = -0.12
var animation_clock: float = 0.0
var left_leg: Node3D
var right_leg: Node3D
var left_arm: Node3D
var right_arm: Node3D

func _ready() -> void:
	name = "رضا"
	_build_character()
	_build_camera()

func _make_material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.88
	return material

func _make_capsule(parent: Node3D, node_name: String, position: Vector3, radius: float, height: float, color: Color) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	mesh_instance.mesh = mesh
	mesh_instance.position = position
	mesh_instance.material_override = _make_material(color)
	parent.add_child(mesh_instance)
	return mesh_instance

func _make_sphere(parent: Node3D, node_name: String, position: Vector3, radius: float, color: Color) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.name = node_name
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	item.mesh = mesh
	item.position = position
	item.material_override = _make_material(color)
	parent.add_child(item)
	return item

func _make_detail_box(parent: Node3D, node_name: String, position: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = size
	item.mesh = mesh
	item.position = position
	item.material_override = _make_material(color)
	parent.add_child(item)
	return item

func _build_character() -> void:
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.38
	capsule.height = 1.8
	collision.shape = capsule
	collision.position.y = 0.9
	add_child(collision)

	# مجسم مؤقت لرضا: جلباب أزرق وعمامة بنية.
	_make_capsule(self, "الجلباب الأزرق", Vector3(0, 0.92, 0), 0.39, 1.65, Color(0.10, 0.25, 0.55))
	_make_capsule(self, "الرأس", Vector3(0, 1.98, 0), 0.27, 0.53, Color(0.66, 0.43, 0.29))
	_make_capsule(self, "العمامة البنية", Vector3(0, 2.25, 0), 0.29, 0.22, Color(0.32, 0.16, 0.08))
	# تفاصيل وجه وملابس مؤقتة لتحسين قراءة الشخصية من منظور الكاميرا.
	_make_sphere(self, "العين اليمنى", Vector3(0.095, 2.03, 0.235), 0.035, Color(0.08, 0.06, 0.04))
	_make_sphere(self, "العين اليسرى", Vector3(-0.095, 2.03, 0.235), 0.035, Color(0.08, 0.06, 0.04))
	_make_sphere(self, "الأنف", Vector3(0, 1.97, 0.265), 0.045, Color(0.57, 0.34, 0.23))
	_make_detail_box(self, "الفم", Vector3(0, 1.89, 0.245), Vector3(0.10, 0.025, 0.025), Color(0.20, 0.08, 0.06))
	_make_detail_box(self, "ياقة الجلباب", Vector3(0, 1.69, 0.30), Vector3(0.25, 0.10, 0.055), Color(0.16, 0.31, 0.58))
	for button_index in range(3):
		_make_sphere(self, "زر الجلباب " + str(button_index + 1), Vector3(0, 1.53 - float(button_index) * 0.17, 0.385), 0.025, Color(0.78, 0.70, 0.48))
	_make_detail_box(self, "حزام قماشي بسيط", Vector3(0, 0.78, 0), Vector3(0.78, 0.09, 0.78), Color(0.08, 0.17, 0.34))

	left_leg = _create_limb("الساق اليسرى", Vector3(-0.17, 0.36, 0), Color(0.18, 0.20, 0.24), 0.13, 0.72)
	right_leg = _create_limb("الساق اليمنى", Vector3(0.17, 0.36, 0), Color(0.18, 0.20, 0.24), 0.13, 0.72)
	left_arm = _create_limb("الذراع اليسرى", Vector3(-0.43, 1.25, 0), Color(0.10, 0.25, 0.55), 0.12, 0.72)
	right_arm = _create_limb("الذراع اليمنى", Vector3(0.43, 1.25, 0), Color(0.10, 0.25, 0.55), 0.12, 0.72)
	_make_sphere(left_arm, "كف اليد", Vector3(0, -0.34, 0), 0.12, Color(0.66, 0.43, 0.29))
	_make_sphere(right_arm, "كف اليد", Vector3(0, -0.34, 0), 0.12, Color(0.66, 0.43, 0.29))

func _create_limb(limb_name: String, limb_position: Vector3, color: Color, radius: float, height: float) -> Node3D:
	var pivot := Node3D.new()
	pivot.name = limb_name
	pivot.position = limb_position
	add_child(pivot)
	_make_capsule(pivot, "المجسم", Vector3(0, -height * 0.42, 0), radius, height, color)
	return pivot

func _build_camera() -> void:
	camera_pivot = Node3D.new()
	camera_pivot.name = "محور الكاميرا"
	camera_pivot.position = Vector3(0, 1.55, 0)
	add_child(camera_pivot)

	camera_arm = SpringArm3D.new()
	camera_arm.name = "ذراع الكاميرا"
	camera_arm.spring_length = camera_distance
	camera_arm.margin = 0.2
	camera_arm.collision_mask = 1
	camera_pivot.add_child(camera_arm)

	camera = Camera3D.new()
	camera.name = "كاميرا رضا"
	camera.position = Vector3(0, 0, 0.15)
	camera.current = true
	camera_arm.add_child(camera)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			if event.pressed:
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			else:
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
			camera_distance = maxf(2.5, camera_distance - 0.5)
			camera_arm.spring_length = camera_distance
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			camera_distance = minf(11.0, camera_distance + 0.5)
			camera_arm.spring_length = camera_distance
	elif event is InputEventScreenDrag:\n\t\trotate_y(-event.relative.x * mouse_sensitivity * 1.25)\n\t\tpitch = clampf(pitch - event.relative.y * mouse_sensitivity * 1.25, -0.65, 0.25)\n\t\tcamera_pivot.rotation.x = pitch\n\telif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		pitch = clampf(pitch - event.relative.y * mouse_sensitivity, -0.65, 0.25)
		camera_pivot.rotation.x = pitch

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	elif velocity.y < 0.0:
		velocity.y = 0.0

	var input_dir := Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
	).normalized()
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	var speed := run_speed if Input.is_action_pressed("run") else walk_speed
	var target_x := direction.x * speed
	var target_z := direction.z * speed
	velocity.x = move_toward(velocity.x, target_x, acceleration * delta)
	velocity.z = move_toward(velocity.z, target_z, acceleration * delta)

	move_and_slide()
	_animate_character(delta)

func _animate_character(delta: float) -> void:
	var horizontal_speed := Vector2(velocity.x, velocity.z).length()
	if horizontal_speed > 0.25 and is_on_floor():
		animation_clock += delta * (10.0 if horizontal_speed < 6.0 else 14.0)
		var swing := sin(animation_clock) * 0.48
		left_leg.rotation.x = swing
		right_leg.rotation.x = -swing
		left_arm.rotation.x = -swing * 0.75
		right_arm.rotation.x = swing * 0.75
	else:
		animation_clock = 0.0
		left_leg.rotation.x = lerp_angle(left_leg.rotation.x, 0.0, delta * 8.0)
		right_leg.rotation.x = lerp_angle(right_leg.rotation.x, 0.0, delta * 8.0)
		left_arm.rotation.x = lerp_angle(left_arm.rotation.x, 0.0, delta * 8.0)
		right_arm.rotation.x = lerp_angle(right_arm.rotation.x, 0.0, delta * 8.0)
