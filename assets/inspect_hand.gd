extends SceneTree

func _initialize() -> void:
	print("HAND INSPECT START")
	var packed := load("res://assets/hand-low-poly.fbx") as PackedScene
	print("packed=", packed)
	if packed == null:
		quit(1)
		return
	var instance := packed.instantiate()
	root.add_child(instance)
	_print_tree(instance)
	quit()

func _print_tree(node: Node) -> void:
	if node is Node3D:
		print("NODE ", node.name, " pos=", node.position, " rot=", node.rotation_degrees, " scale=", node.scale)
	if node is MeshInstance3D:
		print("MESH ", node.name, " aabb=", node.mesh.get_aabb() if node.mesh else "no mesh")
	for child in node.get_children():
		_print_tree(child)
