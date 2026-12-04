class_name PlayerDetector
extends Area3D

# Custom signals so it detects even when spawning inside the player
signal player_entered(player: FPSController)
signal player_exited(player: FPSController)

var _player_in_range: bool = false

func _process(_delta: float) -> void:
	var player_found: FPSController
	
	for body in get_overlapping_bodies():
		if body is FPSController:
			player_found = body
	
	
	if _player_in_range && !player_found:
		_player_in_range = false
		player_exited.emit()
	
	elif !_player_in_range && player_found:
		_player_in_range = true
		player_entered.emit()

func is_player_in_range() -> bool:
	return _player_in_range
