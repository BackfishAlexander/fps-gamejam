@tool
class_name ItemPickup
extends Node3D

@export var item_resource: ItemResource:
	set(value):
		if item_resource != null and item_resource.changed.is_connected(_update_visuals):
			item_resource.changed.disconnect(_update_visuals)
		item_resource = value
		if Engine.is_editor_hint() and item_resource != null and not item_resource.changed.is_connected(_update_visuals):
			item_resource.changed.connect(_update_visuals)
		if is_inside_tree():
			_sync_editor_preview() if Engine.is_editor_hint() else _update_visuals()

@onready var _sprite: Sprite3D = $Sprite3D
@onready var _player_detector: PlayerDetector = $PlayerDetector

var _interact_popup: PackedScene = preload("res://scenes/ui/interact_popup.tscn")
var _popup_instance: InteractPopup
var _pickup_message: String
var _preview_state: Array = []

func _ready() -> void:
	if Engine.is_editor_hint():
		if item_resource != null and not item_resource.changed.is_connected(_update_visuals):
			item_resource.changed.connect(_update_visuals)
		_sync_editor_preview()
		return
	assert(item_resource != null, "ItemPickup must have an ItemResource assigned.")
	assert(item_resource.item_sprite != null, "ItemResource: %s must have a sprite assigned." % item_resource.item_name)
	
	_update_visuals()
	_player_detector.player_entered.connect(_show_popup)
	_player_detector.player_exited.connect(_hide_popup)
	_pickup_message = "Pickup %s" % item_resource.item_name

func _sync_editor_preview() -> void:
	var state: Array = [
		item_resource,
		item_resource.item_sprite if item_resource != null else null,
		item_resource.use_rune_slate if item_resource != null else false,
		item_resource.rune_color if item_resource != null else Color.WHITE,
		item_resource.item_name if item_resource != null else "",
	]
	if state != _preview_state:
		_preview_state = state
		_update_visuals()

func _update_visuals() -> void:
	var sprite: Sprite3D = get_node_or_null("Sprite3D") as Sprite3D
	if sprite == null:
		return
	if item_resource != null and item_resource.item_sprite != null:
		RuneSlateArt.apply_to_sprite3d(sprite, item_resource)
	else:
		sprite.material_override = null

func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		_sync_editor_preview()
		return
	if not item_resource.use_rune_slate:
		_sprite.look_at(FPSController.instance.global_position)

func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint():
		return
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
