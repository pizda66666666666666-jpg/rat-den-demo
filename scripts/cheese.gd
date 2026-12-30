extends Node3D

var eaten := false


func _ready() -> void:
	var mesh_instance := MeshInstance3D.new()
	var prism := PrismMesh.new()
	prism.size = Vector3(0.45, 0.3, 0.35)
	mesh_instance.mesh = prism
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.84, 0.2)
	mesh_instance.material_override = mat
	add_child(mesh_instance)
