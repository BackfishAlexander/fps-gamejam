extends ProjectileModifier

@export var _angle_deg: float = 45
@export var _frequency_seconds: float = 0.8

var _initial_direction: Vector3
var _timer: float = 0.0
var _moving_left: bool = true
var first_time: bool = true

func _apply_effects() -> void:
	_initial_direction = projectile.direction

func _physics_process(delta: float) -> void:
	var angle = deg_to_rad(_angle_deg)
	
	_timer += delta
	if _timer >= _frequency_seconds:
		if _moving_left:
			projectile.direction = _initial_direction.rotated(Vector3.UP, angle)
			_moving_left = false
		else:
			projectile.direction = _initial_direction.rotated(Vector3.UP, -angle)
			_moving_left = true
		
		# The first time needs to be half as long as usual, otherwise it won't move straight
		_timer = 0.0 if !first_time else _frequency_seconds / 2.0
		first_time = false
