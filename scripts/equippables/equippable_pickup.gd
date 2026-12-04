@tool
class_name EquippablePickup
extends Area3D

@export var data: EquippableData:
	set(value):
		data = value
		if is_inside_tree():
			_sync_nodes()

var stored_uses := -2
var pickup_cooldown := 0.0


func _ready() -> void:
	_sync_nodes()
	if Engine.is_editor_hint():
		return
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	if pickup_cooldown > 0.0:
		pickup_cooldown -= delta
		if pickup_cooldown <= 0.0:
			for body in get_overlapping_bodies():
				_on_body_entered(body)


func _on_body_entered(body: Node3D) -> void:
	if Engine.is_editor_hint() or pickup_cooldown > 0.0 or data == null:
		return
	if body.has_method("try_pickup") and body.try_pickup(self):
		queue_free()


func _sync_nodes() -> void:
	var mi := get_node_or_null("MeshInstance3D") as MeshInstance3D
	if mi == null:
		mi = MeshInstance3D.new()
		mi.name = "MeshInstance3D"
		add_child(mi)
	var cs := get_node_or_null("CollisionShape3D") as CollisionShape3D
	if cs == null:
		cs = CollisionShape3D.new()
		cs.name = "CollisionShape3D"
		add_child(cs)
	if data != null and data.world_mesh != null:
		mi.mesh = data.world_mesh
	else:
		var box := BoxMesh.new()
		box.size = data.placeholder_size if data != null else Vector3(0.35, 0.35, 0.35)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = data.placeholder_color if data != null else Color(0.5, 0.5, 0.5, 1.0)
		box.material = mat
		mi.mesh = box
	var shape := BoxShape3D.new()
	shape.size = data.pickup_box_size if data != null else Vector3(0.7, 0.7, 0.7)
	cs.shape = shape
