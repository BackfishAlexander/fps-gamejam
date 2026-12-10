extends GPUParticles3D

@export var blast_damage: float = 20.0
@onready var enemy_detector: Area3D = $EnemyDetector
var explosion_sfx: AudioStream = preload("res://audio/sfx/explosion.ogg")

func _ready() -> void:
	emitting = true
	AudioManager.play_world_sfx(global_position, explosion_sfx, 0.8, 1.2)
	
	await get_tree().physics_frame
	_deal_damage()

func _deal_damage() -> void:
	for body in enemy_detector.get_overlapping_bodies():
		var health_component: HealthComponent = body.get_node_or_null("HealthComponent")
		health_component.take_damage(blast_damage)

func _on_finished() -> void:
	queue_free()
