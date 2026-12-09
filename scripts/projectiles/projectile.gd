class_name Projectile
extends Node3D

signal hit
signal body_hit
signal world_hit

@onready var shape_cast: ShapeCast3D = $ShapeCast3D

var last_hit_target: Node3D

var hit_sfx = preload("res://audio/sfx/hit.ogg")
var body: ProjectileBody
var direction: Vector3
var speed: float
var damage: float
var health: float = 1.0
var is_friendly: bool
var is_invincible: bool
var lifetime_left: float

var _bodies_hit: Array = []

func initialize(props: ProjectileProps):
	direction = props.direction
	speed = props.speed
	damage = props.damage
	health = StatManager.get_stat(Stat.Id.PIERCE, props.health)
	is_friendly = props.is_friendly
	is_invincible = props.is_invincible
	lifetime_left = props.lifetime_seconds
	
func _ready() -> void:
	if body:
		shape_cast.shape = body.collision_shape.shape
	
	if is_friendly:
		shape_cast.set_collision_mask_value(CollisionLayer.ENEMIES, true)
	else:
		shape_cast.set_collision_mask_value(CollisionLayer.PLAYERS, true)
	
	if global_position != global_position + direction:
		look_at(global_position + direction)

func _physics_process(delta: float) -> void:
	lifetime_left -= delta
	if lifetime_left <= 0:
		_destroy_self()
		
	var movement = (direction * speed) * delta
	
	if _shapecast_is_colliding(movement):
		movement *= shape_cast.get_closest_collision_safe_fraction()
		global_position += movement
		_hit_body(shape_cast.get_collider(0))
	
	global_position += movement

func _hit_body(node: Node3D):
	if node in _bodies_hit: return
	Currency.add(5)
	ProjectileSignals.bullet_hit.emit(node, global_position)
	last_hit_target = node
	
	if node is CharacterBody3D:
		body_hit.emit()
		hit.emit()
	
	var health_component: HealthComponent = node.get_node_or_null("HealthComponent")
	if health_component:
		AudioManager.play_world_sfx(global_position, hit_sfx, 0.8, 1.2)
		
		health_component.take_damage(damage)
		health -= 1
		if health <= 0:
			_destroy_self()
	
	if node is StaticBody3D:
		world_hit.emit()
		if is_invincible: return
		hit.emit()
		_destroy_self()
	
	_bodies_hit.append(node)

func _destroy_self() -> void:
	if is_invincible: return
	queue_free()

func _shapecast_is_colliding(movement: Vector3) -> bool:
	shape_cast.target_position = shape_cast.to_local(global_position + movement)
	shape_cast.force_shapecast_update()
	
	if shape_cast.is_colliding():
		return true
	
	return false
