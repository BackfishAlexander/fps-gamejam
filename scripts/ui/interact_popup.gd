class_name InteractPopup
extends CanvasLayer

@export var label_message: String = ""
@onready var _label: Label = $Control/Label
@onready var anim_player: AnimationPlayer = $AnimationPlayer

func _ready() -> void:
	_label.text = "[F] " + label_message
	_label.resized.connect(_set_pivot_to_center)
	_set_pivot_to_center()

func _set_pivot_to_center() -> void:
	_label.pivot_offset = _label.size / 2

func disappear() -> void:
	anim_player.play("disappear")
