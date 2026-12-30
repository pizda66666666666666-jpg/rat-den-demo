extends Node3D

const SPEED := 3.4

var target: Node3D


func _ready() -> void:
	_add_box(Vector3(0.45, 0.35, 0.8), Vector3(0, 0.25, 0), Color(0.13, 0.13, 0.15))
	_add_box(Vector3(0.32, 0.3, 0.32), Vector3(0, 0.38, -0.5), Color(0.13, 0.13, 0.15))
	_add_box(Vector3(0.09, 0.09, 0.55), Vector3(0, 0.4, 0.6), Color(0.13, 0.13, 0.15))
	_add_box(Vector3(0.06, 0.06, 0.04), Vector3(-0.08, 0.42, -0.67), Color(1.0, 0.2, 0.2))
	_add_box(Vector3(0.06, 0.06, 0.04), Vector3(0.08, 0.42, -0.67), Color(1.0, 0.2, 0.2))


func _add_box(size: Vector3, pos: Vector3, color: Color) -> void:
	var mesh_instance := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh_instance.mesh = box
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mesh_instance.material_override = mat
	mesh_instance.position = pos
	add_child(mesh_instance)


func _physics_process(delta: float) -> void:
	if target == null:
		return
	var to_target := target.global_position - global_position
	to_target.y = 0.0
	if to_target.length() > 0.05:
		look_at(global_position + to_target, Vector3.UP)
		global_position += to_target.normalized() * SPEED * delta
