class_name PricePickup
extends Node3D

@export var price: int = 100
@onready var _player_detector: PlayerDetector = $PlayerDetector
@onready var _sprite: Sprite3D = $Sprite3D

var _interact_message: String = "Buy "
var _interact_popup: PackedScene = preload("res://scenes/ui/interact_popup.tscn")
var _popup_instance: InteractPopup
var _resource: Resource

func initialize(buyable_resource: Resource) -> void:
	assert(
		buyable_resource is ItemResource || buyable_resource is EquippableData,
		"PricePickup: %s name must have a proper resource assigned." % name
	)
	
	if buyable_resource is ItemResource:
		RuneSlateArt.apply_to_sprite3d(_sprite, buyable_resource)
	
	# We can change this later once we have proper visuals for the equipment
	elif buyable_resource is EquippableData:
		var label: Label3D = Label3D.new()
		label.text = buyable_resource.display_name
		add_child(label)
		label.global_position = global_position
	
	_player_detector.player_entered.connect(_show_popup)
	_player_detector.player_exited.connect(_hide_popup)
	_interact_message += "$%d" % price
	
	_resource = buyable_resource

func _process(_delta: float) -> void:
	if not (_resource is ItemResource and (_resource as ItemResource).use_rune_slate):
		_sprite.look_at(FPSController.instance.camera.global_position)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pickup"):
		if _player_detector.is_player_in_range():
			_buy()

func _buy() -> void:
	var bought: bool = Currency.buy(price)
	if !bought:
		return
	
	var instance: Node3D
	if _resource is ItemResource:
		instance = Scenes.ITEM_PICKUP.instantiate() as ItemPickup
		instance.item_resource = _resource
	
	elif _resource is EquippableData:
		instance = Scenes.EQUIPPABLE_PICKUP.instantiate() as EquippablePickup
		instance.data = _resource
	
	World.instance.add_child(instance)
	instance.global_position = global_position
	
	if !(_popup_instance == null):
		_hide_popup()
		
	queue_free()

func _show_popup() -> void:
	var instance = _interact_popup.instantiate() as InteractPopup
	assert(instance != null, "interact_popup must be an InteractPopup.")
	instance.label_message = _interact_message
	_popup_instance = instance
	UI.instance.add_child(instance)

func _hide_popup() -> void:
	if is_instance_valid(_popup_instance):
		_popup_instance.disappear()
