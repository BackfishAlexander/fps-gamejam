class_name EquippableContext
extends RefCounted

var player: CharacterBody3D
var camera: Camera3D
var hand_slot: Node
var side := 0
var world: Node3D


func get_aim_origin() -> Vector3:
	return camera.global_position if camera != null else player.global_position


func get_aim_direction() -> Vector3:
	if camera != null:
		return -camera.global_transform.basis.z
	return -player.global_transform.basis.z
