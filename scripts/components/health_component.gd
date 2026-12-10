class_name HealthComponent
extends Node

signal has_died
signal health_changed(new_health: float)

@export var health: float = 100.0
@export var sprite: SpriteBase3D
var _hit_splash_seconds: float = 0.1
var _max_health: float

func _ready() -> void:
	_max_health = health

func set_health(value: float) -> void:
	health = maxf(0.0, value)
	health_changed.emit(health)

func add_health(amount: float) -> void:
	if health >= _max_health:
		return
	
	health += amount
	health = min(100, health)
	health_changed.emit(health)

func take_damage(amount: float):
	if health <= 0:
		return
	health = maxf(0.0, health - amount)
	health_changed.emit(health)
	if health <= 0:
		_die()
		return
	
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
