extends Node3D

const PlayerRatScript = preload("res://scripts/player_rat.gd")
const CatScript = preload("res://scripts/cat.gd")
const CheeseScript = preload("res://scripts/cheese.gd")

enum State { PLAYING, WON, LOST }

var state: State = State.PLAYING
var player
var cat
var cheeses: Array = []
var eaten := 0
var score_label: Label
var message_label: Label
var intro_label: Label


func _ready() -> void:
	_setup_input()
	_setup_environment()
	_build_level()
	_spawn_player()
	_spawn_cheese()
	_spawn_cat()
	_setup_hud()


func _setup_input() -> void:
	var actions := {
		"move_forward": [KEY_W, KEY_UP],
		"move_back": [KEY_S, KEY_DOWN],
		"move_left": [KEY_A, KEY_LEFT],
		"move_right": [KEY_D, KEY_RIGHT],
		"sprint": [KEY_SHIFT],
	}
	for action_name in actions:
		if not InputMap.has_action(action_name):
			InputMap.add_action(action_name)
		for keycode in actions[action_name]:
			var event := InputEventKey.new()
			event.physical_keycode = keycode
			InputMap.action_add_event(action_name, event)


func _setup_environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.04, 0.05, 0.06)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.35, 0.4, 0.45)
	env.ambient_light_energy = 0.35
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)
	var light_positions := [
		Vector3(0, 2.5, 0),
		Vector3(-7, 2.5, -7),
		Vector3(7, 2.5, 7),
		Vector3(7, 2.5, -7),
		Vector3(-7, 2.5, 7),
	]
	for pos in light_positions:
		var light := OmniLight3D.new()
		light.position = pos
		light.light_color = Color(0.65, 1.0, 0.75)
		light.light_energy = 1.6
		light.omni_range = 11.0
		add_child(light)


func _build_level() -> void:
	add_box(Vector3(24, 0.2, 24), Vector3(0, -0.1, 0), Color(0.22, 0.22, 0.24))
	add_box(Vector3(24, 3, 0.5), Vector3(0, 1.5, -12), Color(0.16, 0.17, 0.19))
	add_box(Vector3(24, 3, 0.5), Vector3(0, 1.5, 12), Color(0.16, 0.17, 0.19))
	add_box(Vector3(0.5, 3, 24), Vector3(-12, 1.5, 0), Color(0.16, 0.17, 0.19))
	add_box(Vector3(0.5, 3, 24), Vector3(12, 1.5, 0), Color(0.16, 0.17, 0.19))
	for x in [-6.0, 6.0]:
		for z in [-6.0, 6.0]:
			add_box(Vector3(1, 3, 1), Vector3(x, 1.5, z), Color(0.25, 0.26, 0.28))
	add_pipe(Vector3(0, 2.6, -11.6))
	add_pipe(Vector3(0, 2.6, 11.6))


func add_box(size: Vector3, pos: Vector3, color: Color) -> void:
	var mesh_instance := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh_instance.mesh = box
	mesh_instance.material_override = _material(color)
	mesh_instance.position = pos
	add_child(mesh_instance)
	var body := StaticBody3D.new()
	body.position = pos
	var shape := CollisionShape3D.new()
	var box_shape := BoxShape3D.new()
	box_shape.size = size
	shape.shape = box_shape
	body.add_child(shape)
	add_child(body)


func add_pipe(pos: Vector3) -> void:
	var mesh_instance := MeshInstance3D.new()
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = 0.18
	cylinder.bottom_radius = 0.18
	cylinder.height = 22.0
	mesh_instance.mesh = cylinder
	mesh_instance.material_override = _material(Color(0.3, 0.35, 0.3))
	mesh_instance.position = pos
	mesh_instance.rotation.z = PI / 2.0
	add_child(mesh_instance)


func _material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	return mat


func _spawn_player() -> void:
	player = PlayerRatScript.new()
	player.position = Vector3(0, 0.5, 8)
	add_child(player)


func _spawn_cheese() -> void:
	var spots := [
		Vector3(5, 0.15, 5),
		Vector3(-5, 0.15, 5),
		Vector3(5, 0.15, -5),
		Vector3(-5, 0.15, -5),
		Vector3(0, 0.15, 0),
		Vector3(0, 0.15, -8),
	]
	for spot in spots:
		var cheese = CheeseScript.new()
		cheese.position = spot
		add_child(cheese)
		cheeses.append(cheese)


func _spawn_cat() -> void:
	cat = CatScript.new()
	cat.position = Vector3(-8, 0, -8)
	add_child(cat)
	cat.target = player


func _setup_hud() -> void:
	var hud := CanvasLayer.new()
	add_child(hud)
	score_label = _make_label("Сыр: 0/%d" % cheeses.size(), Vector2(16, 12), HORIZONTAL_ALIGNMENT_LEFT)
	score_label.size = Vector2(400, 40)
	hud.add_child(score_label)
	message_label = _make_label("", Vector2(0, 300), HORIZONTAL_ALIGNMENT_CENTER)
	message_label.size = Vector2(1280, 200)
	hud.add_child(message_label)
	intro_label = _make_label(
		"Вы — крыса в канализации.\nСоберите весь сыр, пока не поймала кошка!\nWASD — бег, Shift — рывок, мышь — обзор, Esc — курсор",
		Vector2(0, 480),
		HORIZONTAL_ALIGNMENT_CENTER
	)
	intro_label.size = Vector2(1280, 120)
	hud.add_child(intro_label)
	get_tree().create_timer(10.0).timeout.connect(func() -> void: intro_label.hide())


func _make_label(text: String, pos: Vector2, align: HorizontalAlignment) -> Label:
	var label := Label.new()
	label.text = text
	label.position = pos
	label.horizontal_alignment = align
	label.add_theme_font_size_override("font_size", 24)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 6)
	return label


func _process(delta: float) -> void:
	if state != State.PLAYING:
		return
	if intro_label.visible and player.velocity.length() > 0.5:
		intro_label.hide()
	for cheese in cheeses:
		if is_instance_valid(cheese) and not cheese.eaten:
			cheese.rotate_y(delta * 2.0)
			if cheese.global_position.distance_to(player.global_position) < 0.8:
				_eat_cheese(cheese)
	if cat.global_position.distance_to(player.global_position) < 0.7:
		_lose()


func _eat_cheese(cheese) -> void:
	cheese.eaten = true
	cheese.hide()
	eaten += 1
	score_label.text = "Сыр: %d/%d" % [eaten, cheeses.size()]
	if eaten >= cheeses.size():
		_win()


func _win() -> void:
	state = State.WON
	player.set_physics_process(false)
	cat.set_physics_process(false)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	message_label.text = "Победа! Весь сыр ваш.\nR — играть заново"


func _lose() -> void:
	state = State.LOST
	player.set_physics_process(false)
	cat.set_physics_process(false)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	message_label.text = "Кошка поймала вас!\nR — ещё раз"


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_R:
		if state != State.PLAYING:
			get_tree().reload_current_scene()
