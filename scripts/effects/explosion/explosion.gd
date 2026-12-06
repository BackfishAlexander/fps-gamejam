extends GPUParticles3D

var explosion_sfx: AudioStream = preload("res://audio/sfx/explosion.ogg")

func _ready() -> void:
	emitting = true
	AudioManager.play_world_sfx(global_position, explosion_sfx, 0.8, 1.2)

func _on_finished() -> void:
	queue_free()
