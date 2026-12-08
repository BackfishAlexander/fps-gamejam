class_name LevelBuilder
extends RefCounted

const CONTAINER_NAME := "LevelGeometry"


static func build_into(parent: Node3D, data: LevelData) -> Node3D:
	clear_from(parent)
	if parent == null or data == null or not data.is_valid():
		return null

	var container := Node3D.new()
	container.name = CONTAINER_NAME

	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = "Mesh"
	mesh_instance.mesh = LevelMeshBuilder.build_mesh(data)
	container.add_child(mesh_instance)

	var body := StaticBody3D.new()
	body.name = "Collision"
	body.collision_layer = 1
	body.collision_mask = 0
	LevelCollisionBuilder.populate_body(body, data)
	container.add_child(body)

	parent.add_child(container)
	return container


static func clear_from(parent: Node3D) -> void:
	if parent == null:
		return
	var existing := parent.get_node_or_null(CONTAINER_NAME)
	if existing != null:
		parent.remove_child(existing)
		existing.queue_free()
