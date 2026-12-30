extends CharacterBody3D

const SPEED := 5.0
const SPRINT_MULT := 1.6
const MOUSE_SENSITIVITY := 0.0025
const CAMERA_HEIGHT := 0.25

var camera: Camera3D
var bob_time := 0.0


func _ready() -> void:
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.15
	capsule.height = 0.4
	shape.shape = capsule
	shape.position = Vector3(0, 0.2, 0)
	add_child(shape)
	camera = Camera3D.new()
	camera.position = Vector3(0, CAMERA_HEIGHT, 0)
	camera.fov = 90.0
	camera.current = true
	add_child(camera)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * MOUSE_SENSITIVITY)
		camera.rotate_x(-event.relative.y * MOUSE_SENSITIVITY)
		camera.rotation.x = clampf(camera.rotation.x, -1.4, 1.4)
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed:
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _physics_process(delta: float) -> void:
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()
	var speed := SPEED
	if Input.is_action_pressed("sprint"):
		speed *= SPRINT_MULT
	if direction.length() > 0.0:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
		bob_time += delta * 16.0
		camera.position.y = CAMERA_HEIGHT + sin(bob_time) * 0.02
	else:
		velocity.x = move_toward(velocity.x, 0.0, SPEED * 4.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, SPEED * 4.0 * delta)
		camera.position.y = lerpf(camera.position.y, CAMERA_HEIGHT, delta * 8.0)
	velocity.y -= 9.8 * delta
	if is_on_floor() and velocity.y < 0.0:
		velocity.y = 0.0
	move_and_slide()
