extends Node3D

const PlayerController = preload("res://scripts/player.gd")

var player_ref: CharacterBody3D
var prompt_label: Label
var message_label: Label
var nearby_site: int = -1
var mostafa_dialogue_index: int = 0
var ramy_dialogue_index: int = 0
var ramy_intro_complete: bool = false
var farm_area_feddans: int = 0
var farm_area_recorded: bool = false
var ramy_dialogue: Array[String] = [
	"رامي: أهلاً يا رضا! سمعت إنك قررت تبدأ موسم قمح جديد؟",
	"رضا: أيوه يا باشمهندس، وعايز أبدأ صح من أول خطوة.",
	"رامي: ممتاز. قبل استلام التقاوي لازم نحدد مساحة الأرض، والصنف المناسب، وميعاد وطريقة الزراعة وفق نشرة القمح.",
	"رضا: يعني مش هاخد تقاوي وخلاص؟",
	"رامي: بالضبط. هنراجع بيانات أرضك ونحسب احتياجاتك، وبعدها نجهز خطة الموسم خطوة بخطوة.",
	"رضا: تمام يا باشمهندس، أنا جاهز أبدأ المهمة!"
]
var mostafa_dialogue: Array[String] = [
	"مصطفى: يا رضا يا ابني! سمعت إنك ناوي تزرع قمح السنة دي؟",
	"رضا: أيوه يا عم مصطفى، وعايز أطلع بموسم يفرّح القلب.",
	"مصطفى: الكلام سهل يا رضا! أنا عندي خبرة سنين، والتحدي بينا في الحقل مش بالكلام.",
	"رضا: قبلت التحدي! بس هنسأل المهندس رامي ونمشي على التوصيات الصح.",
	"مصطفى: اتفقنا. نشوف مين يدير أرضه أحسن ويحقق إنتاج وربح أكبر!"
]
var site_positions: Array[Vector3] = [Vector3(-12, 0, -12), Vector3(0, 0, -34), Vector3(13, 0, -10), Vector3(32, 0, -12), Vector3(-25, 0, -5)]
var site_names: Array[String] = ["بيت رضا", "فدان القمح", "بيت مصطفى", "الترعة", "مركز الإرشاد الزراعي بأبوشحاته – مطاي"]
var site_messages: Array[String] = [
	"بيت رضا: هنا تبدأ الحكاية. استعد لموسم قمح جديد، وراجع أدواتك قبل الخروج إلى الحقل.",
	"فدان القمح: مهمتك القادمة تجهيز الأرض واختيار طريقة الزراعة وميعادها وفق نشرة القمح المعتمدة.",
	"مصطفى: أهو مصطفى واقف قدام بيته! قرّب منه وابدأ أول تعارف بينكما، واستعد لمنافسة ودية في موسم القمح.",
	"الترعة: راقب مورد المياه وخطط للري في موعده. إدارة المياه جزء أساسي من نجاح المحصول.",
	"مركز الإرشاد الزراعي بأبوشحاته – مطاي: هنا تقابل المهندس رامي وتبدأ تجهيز خطة موسم القمح."
]

func _ready() -> void:
	_setup_controls()
	_build_environment()
	_build_ground()
	_build_village()
	_build_mostafa()
	_build_extension_center()
	_build_canal()
	_build_trees()
	_build_wheat_field()
	_spawn_player()
	_build_interaction_sites()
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
	_add_key_action("interact", KEY_E)
	_add_key_action("area_one", KEY_1)
	_add_key_action("area_two", KEY_2)
	_add_key_action("area_three", KEY_3)

func _add_key_action(action: String, key: Key) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	var event := InputEventKey.new()
	event.physical_keycode = key
	InputMap.action_add_event(action, event)

func _add_3d_label(parent: Node3D, label_name: String, value: String, position: Vector3, font_size: int, color: Color) -> Label3D:
	var label := Label3D.new()
	label.name = label_name
	label.text = value
	label.position = position
	label.font_size = font_size
	label.pixel_size = 0.008
	label.modulate = color
	label.outline_size = 8
	label.outline_modulate = Color(0.08, 0.10, 0.07)
	label.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	parent.add_child(label)
	return label

func _material(color: Color, roughness: float = 0.95) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	return material

func _add_box(parent: Node3D, box_name: String, position: Vector3, size: Vector3, color: Color, rotation: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.name = box_name
	var mesh := BoxMesh.new()
	mesh.size = size
	item.mesh = mesh
	item.position = position
	item.rotation_degrees = rotation
	item.material_override = _material(color)
	parent.add_child(item)
	return item

func _add_cylinder(parent: Node3D, item_name: String, position: Vector3, radius: float, height: float, color: Color) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.name = item_name
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	item.mesh = mesh
	item.position = position
	item.material_override = _material(color)
	parent.add_child(item)
	return item

func _build_environment() -> void:
	var world_env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.30, 0.49, 0.68)
	sky_material.sky_horizon_color = Color(0.91, 0.78, 0.58)
	sky_material.ground_bottom_color = Color(0.20, 0.24, 0.16)
	sky_material.ground_horizon_color = Color(0.58, 0.59, 0.45)
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.86, 0.80, 0.66)
	environment.ambient_light_energy = 0.72
	world_env.environment = environment
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.name = "شمس بردنوها"
	sun.rotation_degrees = Vector3(-48, -28, 0)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	add_child(sun)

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
	ground.material_override = _material(Color(0.39, 0.48, 0.25))
	add_child(ground)

	_add_box(self, "الطريق الرئيسي الترابي", Vector3(0, -0.015, 5), Vector3(7, 0.08, 150), Color(0.55, 0.40, 0.25))
	_add_box(self, "حافة الطريق الغربية", Vector3(-3.8, 0.01, 5), Vector3(0.22, 0.12, 150), Color(0.31, 0.39, 0.20))
	_add_box(self, "حافة الطريق الشرقية", Vector3(3.8, 0.01, 5), Vector3(0.22, 0.12, 150), Color(0.31, 0.39, 0.20))

func _build_house(house_name: String, position: Vector3, wall_color: Color, roof_color: Color) -> void:
	var house := Node3D.new()
	house.name = house_name
	house.position = position
	add_child(house)
	_add_box(house, "جدران البيت", Vector3(0, 1.5, 0), Vector3(6, 3, 5), wall_color)
	_add_box(house, "حافة السقف السفلية", Vector3(0, 3.05, 0), Vector3(6.55, 0.18, 5.45), roof_color)
	# سقف مائل من لوحين متقاطعين ليعطي البيت طابعًا ريفيًا بدل السطح المكعب.
	_add_box(house, "ميل السقف الأيمن", Vector3(0, 3.78, 1.12), Vector3(6.85, 0.22, 3.15), Color(0.48, 0.25, 0.15), Vector3(34, 0, 0))
	_add_box(house, "ميل السقف الأيسر", Vector3(0, 3.78, -1.12), Vector3(6.85, 0.22, 3.15), Color(0.48, 0.25, 0.15), Vector3(-34, 0, 0))
	_add_box(house, "قمة السقف", Vector3(0, 4.68, 0), Vector3(6.95, 0.18, 0.22), Color(0.35, 0.18, 0.11))
	_add_box(house, "شريط أسفل الواجهة", Vector3(0, 0.18, 2.53), Vector3(6.05, 0.22, 0.12), Color(0.57, 0.43, 0.29))
	_add_box(house, "مظلة المدخل", Vector3(0, 2.05, 2.75), Vector3(2.0, 0.16, 0.8), roof_color)
	_add_box(house, "إطار الباب", Vector3(0, 0.91, 2.59), Vector3(1.28, 1.95, 0.12), Color(0.83, 0.75, 0.58))
	_add_box(house, "الباب الخشبي", Vector3(0, 0.88, 2.66), Vector3(1.05, 1.75, 0.10), Color(0.25, 0.13, 0.07))
	_add_box(house, "ضلفة الباب اليسرى", Vector3(-0.25, 0.88, 2.72), Vector3(0.035, 1.55, 0.025), Color(0.48, 0.30, 0.17))
	_add_box(house, "ضلفة الباب اليمنى", Vector3(0.25, 0.88, 2.72), Vector3(0.035, 1.55, 0.025), Color(0.48, 0.30, 0.17))
	_add_box(house, "إطار النافذة اليسرى", Vector3(-1.85, 1.75, 2.60), Vector3(1.05, 0.94, 0.12), Color(0.88, 0.78, 0.59))
	_add_box(house, "نافذة يسار", Vector3(-1.85, 1.75, 2.68), Vector3(0.85, 0.75, 0.10), Color(0.20, 0.34, 0.39))
	_add_box(house, "عارضة النافذة اليسرى", Vector3(-1.85, 1.75, 2.75), Vector3(0.07, 0.75, 0.04), Color(0.78, 0.70, 0.54))
	_add_box(house, "حافة النافذة اليسرى", Vector3(-1.85, 1.27, 2.72), Vector3(1.15, 0.10, 0.25), Color(0.82, 0.72, 0.54))
	_add_box(house, "إطار النافذة اليمنى", Vector3(1.85, 1.75, 2.60), Vector3(1.05, 0.94, 0.12), Color(0.88, 0.78, 0.59))
	_add_box(house, "نافذة يمين", Vector3(1.85, 1.75, 2.68), Vector3(0.85, 0.75, 0.10), Color(0.20, 0.34, 0.39))
	_add_box(house, "عارضة النافذة اليمنى", Vector3(1.85, 1.75, 2.75), Vector3(0.07, 0.75, 0.04), Color(0.78, 0.70, 0.54))
	_add_box(house, "حافة النافذة اليمنى", Vector3(1.85, 1.27, 2.72), Vector3(1.15, 0.10, 0.25), Color(0.82, 0.72, 0.54))
	_add_box(house, "عتبة البيت", Vector3(0, 0.08, 2.85), Vector3(1.7, 0.16, 0.65), Color(0.62, 0.54, 0.39))

func _build_village() -> void:
	_build_house("بيت رضا", Vector3(-12, 0, -12), Color(0.76, 0.65, 0.48), Color(0.42, 0.25, 0.15))
	_build_house("بيت مصطفى", Vector3(13, 0, -18), Color(0.70, 0.59, 0.43), Color(0.38, 0.24, 0.16))
	_build_house("بيت من بيوت بردنوها", Vector3(-16, 0, 12), Color(0.79, 0.69, 0.53), Color(0.45, 0.29, 0.18))
	_add_box(self, "سور حوش رضا", Vector3(-12, 0.55, -7.8), Vector3(8, 1.1, 0.18), Color(0.63, 0.52, 0.37))
	_add_box(self, "لافتة القرية", Vector3(0, 2.4, 48), Vector3(7, 1.1, 0.22), Color(0.25, 0.34, 0.20))
	_add_box(self, "عمود لافتة القرية", Vector3(0, 1.2, 48), Vector3(0.18, 2.4, 0.18), Color(0.37, 0.29, 0.19))
	_add_3d_label(self, "اسم القرية", "قرية بردنوها", Vector3(0, 2.38, 47.86), 30, Color(1.0, 0.93, 0.72))

func _build_mostafa() -> void:
	var mostafa := Node3D.new()
	mostafa.name = "مصطفى - الفلاح الكبير"
	mostafa.position = Vector3(13.0, 0.0, -10.0)
	add_child(mostafa)

	# مجسم مبدئي يثبت مكان مصطفى وملامح ملابسه المعتمدة، وليس نموذج الوجه النهائي.
	var body := MeshInstance3D.new()
	body.name = "الجلباب الفاتح"
	var body_mesh := CapsuleMesh.new()
	body_mesh.radius = 0.43
	body_mesh.height = 1.65
	body.mesh = body_mesh
	body.position = Vector3(0, 0.92, 0)
	body.material_override = _material(Color(0.72, 0.68, 0.56))
	mostafa.add_child(body)

	var head := MeshInstance3D.new()
	head.name = "الرأس"
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.29
	head_mesh.height = 0.58
	head.mesh = head_mesh
	head.position = Vector3(0, 1.98, 0)
	head.material_override = _material(Color(0.58, 0.36, 0.24))
	mostafa.add_child(head)

	var turban := MeshInstance3D.new()
	turban.name = "العمامة البيضاء"
	var turban_mesh := CylinderMesh.new()
	turban_mesh.top_radius = 0.30
	turban_mesh.bottom_radius = 0.32
	turban_mesh.height = 0.24
	turban.mesh = turban_mesh
	turban.position = Vector3(0, 2.28, 0)
	turban.material_override = _material(Color(0.91, 0.88, 0.77))
	mostafa.add_child(turban)

	_add_box(mostafa, "الشارب", Vector3(0, 1.88, 0.27), Vector3(0.32, 0.07, 0.07), Color(0.16, 0.11, 0.07))
	_add_box(mostafa, "العصا", Vector3(0.58, 0.78, 0.02), Vector3(0.07, 1.55, 0.07), Color(0.28, 0.16, 0.08))
	_add_box(mostafa, "الذراع اليمنى", Vector3(0.39, 1.25, 0), Vector3(0.18, 0.68, 0.18), Color(0.68, 0.63, 0.52), Vector3(0, 0, -18))
	_add_box(mostafa, "الذراع اليسرى", Vector3(-0.39, 1.25, 0), Vector3(0.18, 0.68, 0.18), Color(0.68, 0.63, 0.52), Vector3(0, 0, 18))
	_add_box(mostafa, "الساق اليمنى", Vector3(0.17, 0.30, 0), Vector3(0.22, 0.60, 0.24), Color(0.25, 0.22, 0.18))
	_add_box(mostafa, "الساق اليسرى", Vector3(-0.17, 0.30, 0), Vector3(0.22, 0.60, 0.24), Color(0.25, 0.22, 0.18))


func _build_extension_center() -> void:
	var center := Node3D.new()
	center.name = "مركز الإرشاد الزراعي بأبوشحاته – مطاي"
	center.position = Vector3(-25.0, 0.0, -5.0)
	add_child(center)
	_add_box(center, "مبنى المركز", Vector3(0, 1.65, 0), Vector3(8.0, 3.3, 6.0), Color(0.83, 0.79, 0.66))
	_add_box(center, "سطح المركز", Vector3(0, 3.38, 0), Vector3(8.5, 0.25, 6.5), Color(0.37, 0.28, 0.19))
	_add_box(center, "باب المركز", Vector3(0, 1.0, 3.06), Vector3(1.2, 2.0, 0.12), Color(0.25, 0.15, 0.08))
	_add_box(center, "نافذة المركز اليسرى", Vector3(-2.4, 1.9, 3.06), Vector3(1.15, 0.9, 0.12), Color(0.20, 0.39, 0.47))
	_add_box(center, "نافذة المركز اليمنى", Vector3(2.4, 1.9, 3.06), Vector3(1.15, 0.9, 0.12), Color(0.20, 0.39, 0.47))
	_add_box(center, "لافتة الإرشاد الزراعي", Vector3(0, 3.0, 3.15), Vector3(5.0, 0.65, 0.16), Color(0.18, 0.36, 0.20))
	_add_3d_label(center, "اسم المركز", "مركز الإرشاد الزراعي\nأبوشحاته - مطاي", Vector3(0, 3.0, 3.04), 18, Color(1.0, 0.96, 0.82))
	_add_box(center, "ممر دخول المركز", Vector3(0, 0.03, 4.8), Vector3(3.0, 0.08, 3.5), Color(0.62, 0.51, 0.36))

	# شخصية رامي هنا مجسم مؤقت لتحديد المكان والملابس، وليست وجهه المرجعي النهائي.
	var ramy := Node3D.new()
	ramy.name = "المهندس رامي - نموذج مؤقت"
	ramy.position = Vector3(0.0, 0.0, 5.7)
	center.add_child(ramy)
	var body := MeshInstance3D.new()
	var body_mesh := CapsuleMesh.new()
	body_mesh.radius = 0.42
	body_mesh.height = 1.55
	body.mesh = body_mesh
	body.position = Vector3(0, 0.9, 0)
	body.material_override = _material(Color(0.16, 0.30, 0.48))
	ramy.add_child(body)
	var vest := _add_box(ramy, "الفيست البيج", Vector3(0, 1.02, 0.22), Vector3(0.76, 0.9, 0.18), Color(0.70, 0.59, 0.39))
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.29
	head_mesh.height = 0.58
	head.mesh = head_mesh
	head.position = Vector3(0, 1.98, 0)
	head.material_override = _material(Color(0.62, 0.40, 0.28))
	ramy.add_child(head)
	_add_box(ramy, "النظارة", Vector3(0, 2.02, 0.27), Vector3(0.48, 0.10, 0.07), Color(0.08, 0.08, 0.07))
	_add_box(ramy, "الساق اليمنى", Vector3(0.16, 0.25, 0), Vector3(0.20, 0.5, 0.22), Color(0.20, 0.22, 0.25))
	_add_box(ramy, "الساق اليسرى", Vector3(-0.16, 0.25, 0), Vector3(0.20, 0.5, 0.22), Color(0.20, 0.22, 0.25))

func _build_canal() -> void:
	_add_box(self, "ضفة الترعة الغربية", Vector3(32, 0.12, -12), Vector3(5.0, 0.35, 105), Color(0.48, 0.39, 0.25))
	_add_box(self, "مياه الترعة", Vector3(32, -0.02, -12), Vector3(3.5, 0.12, 102), Color(0.16, 0.42, 0.53))
	_add_box(self, "ضفة الترعة الشرقية", Vector3(36.3, 0.12, -12), Vector3(5.0, 0.35, 105), Color(0.48, 0.39, 0.25))
	_add_box(self, "كوبري صغير فوق الترعة", Vector3(32, 0.35, 7), Vector3(6.2, 0.45, 5.5), Color(0.59, 0.50, 0.36))
	_add_box(self, "سور الكوبري الأيسر", Vector3(29.2, 0.85, 7), Vector3(0.18, 0.8, 5.5), Color(0.73, 0.68, 0.55))
	_add_box(self, "سور الكوبري الأيمن", Vector3(34.8, 0.85, 7), Vector3(0.18, 0.8, 5.5), Color(0.73, 0.68, 0.55))

func _build_tree(position: Vector3, scale_factor: float = 1.0) -> void:
	var tree := Node3D.new()
	tree.position = position
	tree.scale = Vector3.ONE * scale_factor
	add_child(tree)
	_add_cylinder(tree, "جذع شجرة", Vector3(0, 1.0, 0), 0.22, 2.0, Color(0.31, 0.19, 0.10))
	var crown := MeshInstance3D.new()
	crown.name = "أوراق الشجرة"
	var crown_mesh := SphereMesh.new()
	crown_mesh.radius = 1.25
	crown_mesh.height = 2.1
	crown.mesh = crown_mesh
	crown.position = Vector3(0, 2.45, 0)
	crown.material_override = _material(Color(0.20, 0.39, 0.16))
	tree.add_child(crown)

func _build_palm(position: Vector3, scale_factor: float = 1.0) -> void:
	var palm := Node3D.new()
	palm.name = "نخلة من ريف المنيا"
	palm.position = position
	palm.scale = Vector3.ONE * scale_factor
	add_child(palm)
	_add_cylinder(palm, "جذع النخلة", Vector3(0, 2.15, 0), 0.24, 4.3, Color(0.34, 0.22, 0.12))
	for i in range(9):
		var angle := float(i) * TAU / 9.0
		var frond := _add_box(palm, "سعفة نخيل", Vector3(cos(angle) * 0.95, 4.05, sin(angle) * 0.95), Vector3(2.5, 0.09, 0.30), Color(0.20, 0.38, 0.13))
		frond.rotation = Vector3(deg_to_rad(24.0), angle, deg_to_rad(12.0))
	_add_cylinder(palm, "قلب النخلة", Vector3(0, 4.15, 0), 0.28, 0.42, Color(0.34, 0.43, 0.13))

func _build_trees() -> void:
	var tree_positions := [
		Vector3(-23, 0, -18), Vector3(-22, 0, 1), Vector3(22, 0, -27),
		Vector3(22, 0, -4), Vector3(-25, 0, 25), Vector3(20, 0, 24),
		Vector3(41, 0, 22), Vector3(41, 0, -38)
	]
	for i in range(tree_positions.size()):
		_build_palm(tree_positions[i], 0.90 + float(i % 3) * 0.10)

func _build_wheat_field() -> void:
	var field := _add_box(self, "فدان رضا - حقل القمح", Vector3(0, -0.02, -34), Vector3(48, 0.12, 38), Color(0.31, 0.43, 0.16))
	field.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var soil_material := _material(Color(0.31, 0.23, 0.14))
	_add_box(self, "مسار دخول الفدان", Vector3(0, 0.01, -13.8), Vector3(4.0, 0.08, 1.2), soil_material.albedo_color)

	# استخدام MultiMesh لتجميع نباتات القمح وتقليل عدد أوامر الرسم على الهواتف.
	var stem_material := _material(Color(0.36, 0.56, 0.18))
	var ear_material := _material(Color(0.78, 0.62, 0.22))
	var stem_mesh := CylinderMesh.new()
	stem_mesh.top_radius = 0.025
	stem_mesh.bottom_radius = 0.035
	stem_mesh.height = 0.85
	var ear_mesh := SphereMesh.new()
	ear_mesh.radius = 0.09
	ear_mesh.height = 0.28

	# أوراق جانبية خفيفة لكل نبات لإظهار صفوف القمح بصورة أغنى دون زيادة كبيرة في أوامر الرسم.
	var leaf_mesh := BoxMesh.new()
	leaf_mesh.size = Vector3(0.07, 0.48, 0.13)
	var leaf_multi := MultiMesh.new()
	leaf_multi.transform_format = MultiMesh.TRANSFORM_3D
	leaf_multi.mesh = leaf_mesh
	leaf_multi.instance_count = 576

	var stem_multi := MultiMesh.new()
	stem_multi.transform_format = MultiMesh.TRANSFORM_3D
	stem_multi.mesh = stem_mesh
	stem_multi.instance_count = 288
	var ear_multi := MultiMesh.new()
	ear_multi.transform_format = MultiMesh.TRANSFORM_3D
	ear_multi.mesh = ear_mesh
	ear_multi.instance_count = 288

	var index := 0
	for row in range(12):
		for col in range(24):
			var x := -22.0 + float(col) * 1.9
			var z := -50.0 + float(row) * 3.0
			stem_multi.set_instance_transform(index, Transform3D(Basis(), Vector3(x, 0.43, z)))
			ear_multi.set_instance_transform(index, Transform3D(Basis(), Vector3(x, 0.93, z)))
			var leaf_left := Transform3D(Basis(Vector3(0, 0, 1), deg_to_rad(-28.0)), Vector3(x - 0.11, 0.30, z + 0.02))
			var leaf_right := Transform3D(Basis(Vector3(0, 0, 1), deg_to_rad(28.0)), Vector3(x + 0.11, 0.30, z - 0.02))
			leaf_multi.set_instance_transform(index * 2, leaf_left)
			leaf_multi.set_instance_transform(index * 2 + 1, leaf_right)
			index += 1

	var leaves := MultiMeshInstance3D.new()
	leaves.name = "أوراق نباتات القمح"
	leaves.multimesh = leaf_multi
	leaves.material_override = stem_material
	leaves.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(leaves)

	var stems := MultiMeshInstance3D.new()
	stems.name = "سيقان القمح المجمعة"
	stems.multimesh = stem_multi
	stems.material_override = stem_material
	stems.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(stems)

	var ears := MultiMeshInstance3D.new()
	ears.name = "سنابل القمح المجمعة"
	ears.multimesh = ear_multi
	ears.material_override = ear_material
	ears.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ears)

func _spawn_player() -> void:
	player_ref = PlayerController.new()
	player_ref.position = Vector3(0, 0.1, 8)
	add_child(player_ref)

func _build_interaction_sites() -> void:
	for i in range(site_positions.size()):
		var marker := Node3D.new()
		marker.name = "علامة تفاعل - " + site_names[i]
		marker.position = site_positions[i] + Vector3(0, 0.15, 0)
		add_child(marker)
		_add_cylinder(marker, "قاعدة العلامة", Vector3(0, 0.18, 0), 0.42, 0.12, Color(0.83, 0.66, 0.20))
		_add_box(marker, "لوحة المكان", Vector3(0, 1.05, 0), Vector3(1.8, 0.75, 0.12), Color(0.22, 0.31, 0.19))

func _process(_delta: float) -> void:
	if player_ref == null or prompt_label == null:
		return
	nearby_site = -1
	var nearest_distance := 5.0
	for i in range(site_positions.size()):
		var distance := player_ref.global_position.distance_to(site_positions[i])
		if distance < nearest_distance:
			nearest_distance = distance
			nearby_site = i
	if nearby_site >= 0:
		prompt_label.text = "اضغط E للتفاعل: " + site_names[nearby_site]
	else:
		prompt_label.text = "المهمة الأولى: اذهب إلى مركز الإرشاد الزراعي بأبوشحاته وقابل المهندس رامي"
	if Input.is_action_just_pressed("interact") and nearby_site >= 0:
		if nearby_site == 2:
			message_label.text = mostafa_dialogue[mostafa_dialogue_index]
			mostafa_dialogue_index = (mostafa_dialogue_index + 1) % mostafa_dialogue.size()
		elif nearby_site == 4:
			if not ramy_intro_complete:
				message_label.text = ramy_dialogue[ramy_dialogue_index]
				ramy_dialogue_index += 1
				if ramy_dialogue_index >= ramy_dialogue.size():
					ramy_intro_complete = true
					message_label.text += "\n\nرامي: أول خطوة في مهمتك تسجيل مساحة الأرض. اضغط 1 لفدان، أو 2 لفدانين، أو 3 لثلاثة أفدنة."
			elif not farm_area_recorded:
				message_label.text = "رامي: سجل مساحة أرضك يا رضا: 1 = فدان، 2 = فدانان، 3 = ثلاثة أفدنة."
		else:
			message_label.text = site_messages[nearby_site]
	if nearby_site == 4 and ramy_intro_complete and not farm_area_recorded:
		if Input.is_action_just_pressed("area_one"):
			_record_farm_area(1)
		elif Input.is_action_just_pressed("area_two"):
			_record_farm_area(2)
		elif Input.is_action_just_pressed("area_three"):
			_record_farm_area(3)


func _record_farm_area(area: int) -> void:
	farm_area_feddans = area
	farm_area_recorded = true
	message_label.text = "رامي: تمام يا رضا، سجلنا مساحة أرضك: " + str(farm_area_feddans) + " فدان.\nالخطوة التالية مراجعة الصنف وميعاد وطريقة الزراعة وفق نشرة القمح، ثم حساب احتياجات التقاوي."
	prompt_label.text = "تم تسجيل مساحة الأرض - المهمة الأولى"
func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "واجهة اللعبة"
	add_child(layer)
	var root := Control.new()
	root.name = "أدوات التحكم باللمس"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	layer.add_child(root)

	var title := Label.new()
	title.text = "قرية بردنوها | مغامرة رضا"
	title.position = Vector2(18, 14)
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color(1, 0.95, 0.78))
	title.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	root.add_child(title)

	prompt_label = Label.new()
	prompt_label.position = Vector2(18, 52)
	prompt_label.size = Vector2(700, 52)
	prompt_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	prompt_label.add_theme_font_size_override("font_size", 18)
	prompt_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.35))
	prompt_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.95))
	root.add_child(prompt_label)

	message_label = Label.new()
	message_label.position = Vector2(18, 108)
	message_label.size = Vector2(760, 105)
	message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message_label.add_theme_font_size_override("font_size", 17)
	message_label.add_theme_color_override("font_color", Color(1, 1, 1))
	message_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.95))
	root.add_child(message_label)

	# لوحة حركة كبيرة وواضحة للموبايل.
	var pad := GridContainer.new()
	pad.name = "عصا الحركة"
	pad.columns = 3
	pad.position = Vector2(22, -222)
	pad.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	pad.add_theme_constant_override("h_separation", 7)
	pad.add_theme_constant_override("v_separation", 7)
	root.add_child(pad)
	_add_touch_spacer(pad)
	_add_touch_button(pad, "▲", "move_forward", Vector2(66, 58))
	_add_touch_spacer(pad)
	_add_touch_button(pad, "◀", "move_left", Vector2(66, 58))
	_add_touch_button(pad, "▼", "move_back", Vector2(66, 58))
	_add_touch_button(pad, "▶", "move_right", Vector2(66, 58))

	var actions := VBoxContainer.new()
	actions.name = "أزرار المغامرة"
	actions.position = Vector2(-128, -230)
	actions.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	actions.add_theme_constant_override("separation", 10)
	root.add_child(actions)
	_add_touch_button(actions, "تفاعل", "interact", Vector2(118, 58))
	_add_touch_button(actions, "جري", "run", Vector2(118, 58))
	_add_touch_button(actions, "فدان", "area_one", Vector2(118, 48))
	_add_touch_button(actions, "فدانان", "area_two", Vector2(118, 48))
	_add_touch_button(actions, "3 أفدنة", "area_three", Vector2(118, 48))

	var camera_hint := Label.new()
	camera_hint.text = "اسحب بإصبعك في مساحة المشهد لتدوير الكاميرا"
	camera_hint.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	camera_hint.position = Vector2(0, -28)
	camera_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	camera_hint.add_theme_font_size_override("font_size", 14)
	camera_hint.add_theme_color_override("font_color", Color(1, 1, 1, 0.82))
	root.add_child(camera_hint)

func _add_touch_spacer(parent: GridContainer) -> void:
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(66, 58)
	parent.add_child(spacer)

func _add_touch_button(parent: Container, caption: String, action: String, button_size: Vector2) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = button_size
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 20)
	button.add_theme_color_override("font_color", Color(1, 1, 1))
	button.add_theme_color_override("font_pressed_color", Color(1.0, 0.85, 0.35))
	button.add_theme_stylebox_override("normal", _touch_style(Color(0.10, 0.20, 0.15, 0.78)))
	button.add_theme_stylebox_override("pressed", _touch_style(Color(0.22, 0.42, 0.22, 0.95)))
	button.add_theme_stylebox_override("hover", _touch_style(Color(0.16, 0.31, 0.20, 0.88)))
	button.button_down.connect(_on_touch_down.bind(action))
	button.button_up.connect(_on_touch_up.bind(action))
	parent.add_child(button)

func _touch_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = Color(0.92, 0.82, 0.53, 0.9)
	style.set_border_width_all(2)
	style.set_corner_radius_all(14)
	style.content_margin_left = 8
	style.content_margin_right = 8
	style.content_margin_top = 5
	style.content_margin_bottom = 5
	return style

func _on_touch_down(action: String) -> void:
	if InputMap.has_action(action):
		Input.action_press(action)

func _on_touch_up(action: String) -> void:
	if InputMap.has_action(action):
		Input.action_release(action)
