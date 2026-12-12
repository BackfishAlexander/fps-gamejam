extends AudioStreamPlayer


@export var pitch_reset_time: float = 5.0
@export var pitch_step_amount: float = 0.01
@export var max_pitch_scale: float = 2.5
var _reset_timer: float
var _current_pitch: float = 1.0
var _base_pitch: float = 1.0

func _ready() -> void:
	DropManager.nugget_collected.connect(_play_pickup_sound)
	_reset_timer = pitch_reset_time

func _physics_process(delta: float) -> void:
	if _reset_timer > 0.0:
		_reset_timer -= delta
		
	if _reset_timer <= 0:
		_current_pitch = _base_pitch

func _play_pickup_sound() -> void:
	_reset_timer = pitch_reset_time
	pitch_scale = min(max_pitch_scale, _current_pitch)
	play()
	_current_pitch += pitch_step_amount
