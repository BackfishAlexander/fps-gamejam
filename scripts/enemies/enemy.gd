class_name Enemy
extends CharacterBody3D

enum State { IDLE, CHASE, ATTACK, DYING }

@export var max_health: float = 50.0
@export var move_speed: float = 3.5
@export var aggro_range: float = 14.0
@export var attack_range: float = 2.0
@export var attack_rate: float = 1.0
@export var attack_duration: float = 0.6
@export var death_duration: float = 0.35
@export var damage: float = 10.0

@onready var sprite: AnimatedSprite3D = $AnimatedSprite3D
@onready var health_component: HealthComponent = $HealthComponent
@onready var collision_shape: CollisionShape3D = $CollisionShape3D

var state: int = State.IDLE
var attack_timer: float = 0.0
var cooldown_timer: float = 0.0
var death_timer: float = 0.0
var base_sprite_pos: Vector3
var base_sprite_scale: Vector3
var source_scene: PackedScene
var active_index: int = -1
var is_active: bool = false

func _ready() -> void:
	set_process(false)
	set_physics_process(false)
	base_sprite_pos = sprite.position
	base_sprite_scale = sprite.scale
	health_component.has_died.connect(_on_died)
	if not is_active:
		health_component.set_health(max_health)
		sprite.play(&"idle")
		EnemyManager.register(self)

func activate(pos: Vector3) -> void:
	global_position = pos
	state = State.IDLE
	attack_timer = 0.0
	cooldown_timer = 0.0
	death_timer = 0.0
	is_active = true
	visible = true
	collision_shape.disabled = false
	sprite.position = base_sprite_pos
	sprite.scale = base_sprite_scale
	sprite.modulate = Color.WHITE
	health_component.set_health(max_health)
	sprite.play(&"idle")

func deactivate() -> void:
	is_active = false
	visible = false
	collision_shape.disabled = true
	sprite.stop()

func _on_died() -> void:
	if is_active and state != State.DYING:
		EnemyManager.begin_death(self)
