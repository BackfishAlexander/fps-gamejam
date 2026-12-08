class_name HealthComponent
extends Node

signal has_died

@export var health: float = 100.0
@export var sprite: SpriteBase3D
var _hit_splash_seconds: float = 0.1


func take_damage(amount: float):
	health -= amount
	if health <= 0:
		_die()
	
	if sprite:
		_play_hit_flash(sprite)

func _die() -> void:
	has_died.emit()

func _play_hit_flash(flash_sprite: SpriteBase3D) -> void:
	flash_sprite.modulate = Color.RED
	
	var timer: Timer = Timer.new()
	timer.autostart = true
	timer.wait_time = _hit_splash_seconds
	timer.one_shot = true
	timer.timeout.connect(func():
		flash_sprite.modulate = Color.WHITE
		timer.queue_free()
	)
	
	add_child(timer)
