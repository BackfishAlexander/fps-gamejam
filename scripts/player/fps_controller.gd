class_name FPSController
extends CharacterBody3D

static var instance: FPSController

@export var move_speed := 6.0
@export var jump_velocity := 4.8
@export var mouse_sensitivity := 0.0025

var _pitch := 0.0

@onready var camera: Camera3D = $Camera3D
@onready var inventory: HandInventory = $HandInventory
@onready var item_manager: ItemManager = $ItemManager
@onready var health_component: HealthComponent = $HealthComponent
@onready var nugget_magnet: NuggetMagnet = $NuggetMagnet


func _ready() -> void:
	instance = self
	inventory.initialize(self, camera)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	Signals.player_ready.emit()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		_pitch = clampf(_pitch - event.relative.y * mouse_sensitivity, -1.45, 1.45)
		camera.rotation.x = _pitch
	elif event is InputEventMouseButton:
		if event.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			return
		if event.button_index == MOUSE_BUTTON_LEFT:
			inventory.set_use_held(HandSlot.Side.LEFT, event.pressed)
			if event.pressed:
				inventory.use_left()
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			inventory.set_use_held(HandSlot.Side.RIGHT, event.pressed)
			if event.pressed:
				inventory.use_right()
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED
		elif event.keycode == KEY_Q:
			inventory.drop_left()
		elif event.keycode == KEY_E:
			inventory.drop_right()


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= ProjectSettings.get_setting("physics/3d/default_gravity") * delta
	elif Input.is_action_pressed("jump"):
		velocity.y = jump_velocity

	var input_dir := Vector2(
		float(Input.is_action_pressed("right")) - float(Input.is_action_pressed("left")),
		float(Input.is_action_pressed("backward")) - float(Input.is_action_pressed("forward"))
	).normalized()
	var dir := (transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()
	velocity.x = dir.x * StatManager.get_stat(Stat.Id.SPEED, move_speed)
	velocity.z = dir.z * StatManager.get_stat(Stat.Id.SPEED, move_speed)
	move_and_slide()


func try_pickup(pickup: EquippablePickup) -> bool:
	return inventory.try_pickup(pickup)


func _on_tree_exited() -> void:
	instance = null
	print(instance)
