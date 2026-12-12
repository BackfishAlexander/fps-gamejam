extends Label

var _tween: Tween

var _max_scale: float = 1.5
var _scale_reset_time: float = 1.0
var _reset_timer: float
var _scale_step_amount: float = 0.01
var _current_scale_bonus: float = 0.0
var _mid_flash_color: Color= Color(1.686, 0.531, 0.0, 1.0)
var _high_flash_color: Color = Color(1.686, 0.256, 0.051, 1.0)
var _mid_flash_treshold: float = 0.4
var _high_flash_treshold: float = 1.0


func _ready() -> void:
	_reset_timer = _scale_reset_time
	_display_currency(Currency.get_balance())
	Currency.balance_updated.connect(_display_currency)
	pivot_offset = size / 2.0

func _process(delta: float) -> void:
	if _reset_timer > 0.0:
		_reset_timer -= delta
		
	if _reset_timer <= 0:
		_current_scale_bonus = 0.0

func _display_currency(amount: int) -> void:
	text = "$%d" % amount
	_play_anim()

func _play_anim() -> void:
	if _tween:
		_tween.kill()
	
	_reset_timer = _scale_reset_time
	
	if _current_scale_bonus > _mid_flash_treshold:
		modulate = _mid_flash_color
	
	if _current_scale_bonus > _high_flash_treshold:
		modulate = _high_flash_color
	
	_tween = create_tween().set_parallel(true)
	scale = Vector2(1, 1) * min(1.2 + _current_scale_bonus, _max_scale)
	_tween.set_trans(Tween.TRANS_BACK)
	_tween.set_ease(Tween.EASE_OUT)
	_tween.tween_property(self, "scale", Vector2(1, 1), max(0.15 * _current_scale_bonus, 0.15))
	_tween.tween_property(self, "modulate", Color.WHITE, 0.3)\
		.set_delay(_scale_reset_time)
	
	_current_scale_bonus += _scale_step_amount
