extends ProjectileModifier

@onready var enemy_detector: Area3D = $EnemyDetector

func _apply_effects() -> void:
	projectile.body_hit.connect(_change_direction_to_nearby_enemy)

func _change_direction_to_nearby_enemy() -> void:
	if enemy_detector.get_overlapping_bodies().is_empty(): return
	
	var deflect_target: Node3D = null
	
	var overlapping_bodies = enemy_detector.get_overlapping_bodies()
	if overlapping_bodies.is_empty(): return
	
	if projectile.last_hit_target in overlapping_bodies:
		overlapping_bodies.erase(projectile.last_hit_target)
	
	if overlapping_bodies.is_empty():
		return
		
	deflect_target = overlapping_bodies[randi_range(0, len(overlapping_bodies) - 1)]
	
	if deflect_target == null: return
	projectile.direction = (deflect_target.global_position - global_position).normalized()
	
	_set_correct_bodies_hit()

# It needs to set the bodies hit to only include the last hit, otherwise it can't bounce between enemies
func _set_correct_bodies_hit() -> void:
	var last_hit = projectile.last_hit_target
	projectile._bodies_hit.clear()
	projectile._bodies_hit.append(last_hit)
