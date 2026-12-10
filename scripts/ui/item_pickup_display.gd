class_name PickupInfoDisplay
extends Control

signal finished

@onready var texture_rect: TextureRect = $TextureRect
@onready var name_label: Label = $Name
@onready var description_label: Label = $Description
@onready var _anim_player: AnimationPlayer = $AnimationPlayer

var item_resource: ItemResource

func _ready() -> void:
	assert(item_resource != null, "ItemPickupDisplay must have an item_resource set.")
	RuneSlateArt.apply_to_texture_rect(texture_rect, item_resource)
	name_label.text = item_resource.item_name
	description_label.text = item_resource.item_description

func _play_disappear_animation() -> void:
	_anim_player.play_backwards("appear")
	_anim_player.animation_finished.connect(_finish)

func _finish(_anim_name) -> void:
	finished.emit()
	queue_free()
