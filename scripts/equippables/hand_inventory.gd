class_name HandInventory
extends Node

signal hand_changed(side: int, data: EquippableData)
signal hand_used(side: int, data: EquippableData)

@export var empty_hand_data: EquippableData
@export var pickup_scene: PackedScene
@export var right_hand_view_path: NodePath
@export var left_hand_view_path: NodePath
@export var drop_distance := 1.15
@export var drop_height_offset := 0.25
@export var drop_pickup_cooldown := 0.6

var right_slot: HandSlot
var left_slot: HandSlot

var _player: CharacterBody3D
var _camera: Camera3D
var _hold_left := false
var _hold_right := false


func initialize(owner_player: CharacterBody3D, owner_camera: Camera3D) -> void:
	_player = owner_player
	_camera = owner_camera
	var right_view := get_node_or_null(right_hand_view_path) as HandView
	var left_view := get_node_or_null(left_hand_view_path) as HandView

	right_slot = HandSlot.new()
	right_slot.name = "RightSlot"
	add_child(right_slot)
	right_slot.initialize(HandSlot.Side.RIGHT, _player, _camera, right_view, empty_hand_data)
	right_slot.item_changed.connect(_on_slot_item_changed)
	right_slot.item_used.connect(_on_slot_item_used)

	left_slot = HandSlot.new()
	left_slot.name = "LeftSlot"
	add_child(left_slot)
	left_slot.initialize(HandSlot.Side.LEFT, _player, _camera, left_view, empty_hand_data)
	left_slot.item_changed.connect(_on_slot_item_changed)
	left_slot.item_used.connect(_on_slot_item_used)


func _process(delta: float) -> void:
	if right_slot == null or left_slot == null:
		return
	right_slot.tick(delta)
	left_slot.tick(delta)
	if _hold_right and right_slot.can_hold_use():
		right_slot.try_use()
	if _hold_left and left_slot.can_hold_use():
		left_slot.try_use()


func try_pickup(pickup: EquippablePickup) -> bool:
	if pickup == null or pickup.data == null:
		return false
	if right_slot.is_empty():
		right_slot.equip(pickup.data, pickup.stored_uses)
		return true
	if left_slot.is_empty():
		left_slot.equip(pickup.data, pickup.stored_uses)
		return true
	return false


func use_left() -> bool:
	return left_slot.try_use() if left_slot != null else false


func use_right() -> bool:
	return right_slot.try_use() if right_slot != null else false


func set_use_held(side: int, held: bool) -> void:
	if side == HandSlot.Side.LEFT:
		_hold_left = held
	else:
		_hold_right = held


func drop_left() -> void:
	_drop_slot(left_slot)


func drop_right() -> void:
	_drop_slot(right_slot)


func get_slot(side: int) -> HandSlot:
	return right_slot if side == HandSlot.Side.RIGHT else left_slot


func _drop_slot(slot: HandSlot) -> void:
	if slot == null or slot.is_empty():
		return
	var dropped := slot.detach_for_drop()
	if dropped.is_empty():
		return
	var pickup: EquippablePickup
	if pickup_scene != null:
		pickup = pickup_scene.instantiate() as EquippablePickup
	if pickup == null:
		pickup = EquippablePickup.new()
	pickup.data = dropped.data
	pickup.stored_uses = dropped.uses
	pickup.pickup_cooldown = drop_pickup_cooldown
	var forward := -_player.global_transform.basis.z
	forward.y = 0.0
	forward = forward.normalized()
	pickup.position = _player.global_position + forward * drop_distance + Vector3(0.0, drop_height_offset, 0.0)
	_player.get_parent().add_child(pickup)
	var dropped_behavior: EquippableBehavior = dropped.behavior
	if dropped_behavior != null:
		dropped_behavior.on_drop(dropped.context, pickup)


func _on_slot_item_changed(side: int, data: EquippableData) -> void:
	hand_changed.emit(side, data)


func _on_slot_item_used(side: int, data: EquippableData) -> void:
	hand_used.emit() # Temporarily removed the arguments to make the signal work
