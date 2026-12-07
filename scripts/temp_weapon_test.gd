# This is just a temporary script to see if the weapon works (and to showcase it)
extends Node3D

# Usually you'd check if these two are the correct type which I haven't done in this script
@export var projectile_body: PackedScene
@export var projectile_modifiers: Array[PackedScene]

var player: FPSController
var projectile: PackedScene = preload('res://scenes/projectiles/projectile.tscn')

func _ready() -> void:
	player = get_parent()

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("temp_shoot"):
		_shoot()

func _shoot() -> void:
	var projectile_instance: Projectile = projectile.instantiate()
	
	var body_instance: ProjectileBody = projectile_body.instantiate()
	projectile_instance.add_child(body_instance)
	
	for modifier in projectile_modifiers:
		projectile_instance.add_child(modifier.instantiate())
	
	var direction = -player.instance.camera.global_transform.basis.z
	
	var projectile_props: ProjectileProps = ProjectileProps.new()
	projectile_props.direction = direction
	projectile_props.speed = 10
	projectile_props.damage = 20
	projectile_props.is_friendly = true
	
	projectile_instance.initialize(projectile_props)
	ProjectileManager.spawn_projectile(projectile_instance, player.instance.camera.global_position)
