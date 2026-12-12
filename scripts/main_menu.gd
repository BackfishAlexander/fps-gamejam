extends Node3D

@export var cam: Camera3D
@onready var enemy_spawns: Node3D = $EnemySpawns
var goblin: PackedScene = preload("res://scenes/enemies/goblin.tscn")

func _ready() -> void:
	call_deferred("_spawn_enemies")

func _physics_process(_delta: float) -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	
	var mouse_pos: Vector2 = get_viewport().get_mouse_position()
	var mouse_hit = Plane(Vector3.UP, 0.0).intersects_ray(
		cam.project_ray_origin(mouse_pos),
		cam.project_ray_normal(mouse_pos)
	)
	
	if mouse_hit != null:
		FPSController.instance.global_position = mouse_hit
	
func _spawn_enemies() -> void:
	for spawn: Marker3D in enemy_spawns.get_children():
		if !(spawn is Marker3D): continue
		var pos: Vector3 = Vector3(spawn.global_position.x, 0, spawn.global_position.z)
		EnemyManager.spawn(goblin, pos)
	
