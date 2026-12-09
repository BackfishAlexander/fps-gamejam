class_name ItemPickup
extends Node3D

@export var item_resource: ItemResource
@onready var _sprite: Sprite3D = $Sprite3D
@onready var _player_detector: PlayerDetector = $PlayerDetector

var _interact_popup: PackedScene = preload("res://scenes/ui/interact_popup.tscn")
var _popup_instance: InteractPopup
var _pickup_message: String

func _ready() -> void:
	assert(item_resource != null, "ItemPickup must have an ItemResource assigned.")
	assert(item_resource.item_sprite != null, "ItemResource: %s must have a sprite assigned." % item_resource.item_name)
	
	_sprite.texture = item_resource.item_sprite
	_sprite.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y # Placeholder
	_player_detector.player_entered.connect(_show_popup)
	_player_detector.player_exited.connect(_hide_popup)
	_pickup_message = "Pickup %s" % item_resource.item_name

func _process(_delta: float) -> void:
	_sprite.look_at(FPSController.instance.global_position)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pickup"):
		if _player_detector.is_player_in_range():
			_pickup()

func _pickup() -> void:
	FPSController.instance.item_manager.add_item(item_resource)
	_popup_instance.disappear()
	PickupInfo.instance.add_item_to_queue(item_resource)
	queue_free()

func _show_popup() -> void:
	var instance = _interact_popup.instantiate() as InteractPopup
	assert(instance != null, "interact_popup must be an InteractPopup.")
	instance.label_message = _pickup_message
	_popup_instance = instance
	UI.instance.add_child(instance)

func _hide_popup() -> void:
	if is_instance_valid(_popup_instance):
		_popup_instance.disappear()
