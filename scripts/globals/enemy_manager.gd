extends Node

var attack_rate_multiplier: float = 1.0
var updates_per_tick: int = 250

var _enemies: Array[Enemy] = []
var _dying: Array[Enemy] = []
var _pools: Dictionary = {}
var _cursor: int = 0

var attack_sfx: AudioStream = preload("res://audio/sfx/goblin_attack.ogg")

func _ready() -> void:
	get_tree().scene_changed.connect(_reset)

func spawn(scene: PackedScene, pos: Vector3) -> Enemy:
	if scene == null or World.instance == null:
		return null
	var pool: Array = _pools.get(scene, [])
	var enemy: Enemy = null
	while not pool.is_empty():
		var candidate: Enemy = pool.pop_back()
		if is_instance_valid(candidate):
			enemy = candidate
			break
	if enemy == null:
		enemy = scene.instantiate() as Enemy
		enemy.collision_layer = 0
		enemy.set_collision_mask_value(CollisionLayer.ENEMIES, true)
		enemy.set_collision_layer_value(CollisionLayer.ENEMIES, true)
		if enemy == null:
			return null
		enemy.source_scene = scene
		enemy.is_active = true
		World.instance.add_child(enemy)
	enemy.activate(pos)
	register(enemy)
	return enemy

func spawn_many(scene: PackedScene, positions: Array[Vector3]) -> Array[Enemy]:
	var spawned: Array[Enemy] = []
	for pos in positions:
		var enemy: Enemy = spawn(scene, pos)
		if enemy != null:
			spawned.append(enemy)
	return spawned

func prewarm(scene: PackedScene, count: int) -> void:
	if scene == null or World.instance == null:
		return
	var pool: Array = _pools.get(scene, [])
	_pools[scene] = pool
	for i in count:
		var enemy: Enemy = scene.instantiate() as Enemy
		if enemy == null:
			break
		enemy.source_scene = scene
		enemy.is_active = true
		World.instance.add_child(enemy)
		enemy.deactivate()
		pool.append(enemy)

func register(enemy: Enemy) -> void:
	if enemy == null or enemy.active_index != -1:
		return
	enemy.is_active = true
	enemy.active_index = _enemies.size()
	_enemies.append(enemy)

func begin_death(enemy: Enemy) -> void:
	if enemy == null or enemy.state == Enemy.State.DYING:
		return
	_remove_active(enemy)
	if not is_instance_valid(enemy):
		return
	enemy.state = Enemy.State.DYING
	enemy.death_timer = maxf(0.05, enemy.death_duration)
	enemy.collision_shape.disabled = true
	enemy.sprite.stop()
	enemy.sprite.modulate = Color(1.0, 0.25, 0.25, 1.0)
	_dying.append(enemy)
	Signals.enemy_killed.emit(enemy)

func despawn(enemy: Enemy) -> void:
	if enemy == null:
		return
	_remove_active(enemy)
	if not is_instance_valid(enemy):
		return
	enemy.deactivate()
	if enemy.source_scene != null:
		var pool: Array = _pools.get(enemy.source_scene, [])
		_pools[enemy.source_scene] = pool
		pool.append(enemy)
	else:
		enemy.queue_free()

func clear_all() -> void:
	while not _enemies.is_empty():
		despawn(_enemies[_enemies.size() - 1])
	while not _dying.is_empty():
		var corpse: Enemy = _dying.pop_back()
		despawn(corpse)
	_cursor = 0

func get_active_count() -> int:
	return _enemies.size()

func _remove_active(enemy: Enemy) -> void:
	var idx: int = enemy.active_index
	if idx < 0 or idx >= _enemies.size() or _enemies[idx] != enemy:
		return
	var last_idx: int = _enemies.size() - 1
	if idx != last_idx:
		var moved: Enemy = _enemies[last_idx]
		_enemies[idx] = moved
		if is_instance_valid(moved):
			moved.active_index = idx
	_enemies.pop_back()
	enemy.active_index = -1

func _physics_process(delta: float) -> void:
	if not _dying.is_empty():
		_step_dying(delta)

	var count: int = _enemies.size()
	if count == 0 or FPSController.instance == null:
		return
	var player_pos: Vector3 = FPSController.instance.global_position
	var player_health: HealthComponent = FPSController.instance.health_component
	var batch: int = mini(count, updates_per_tick)
	var step_delta: float = delta * (float(count) / float(batch))

	for i in batch:
		if _enemies.is_empty():
			break
		_cursor %= _enemies.size()
		var enemy: Enemy = _enemies[_cursor]
		if not is_instance_valid(enemy) or not enemy.is_active:
			_remove_active(enemy)
			continue
		_cursor += 1
		_step_enemy(enemy, player_pos, player_health, step_delta)

func _step_dying(delta: float) -> void:
	var i: int = _dying.size() - 1
	while i >= 0:
		var enemy: Enemy = _dying[i]
		if not is_instance_valid(enemy):
			_dying.remove_at(i)
			i -= 1
			continue
		enemy.death_timer -= delta
		if enemy.death_timer <= 0.0:
			_dying.remove_at(i)
			despawn(enemy)
		else:
			var t: float = clampf(1.0 - enemy.death_timer / maxf(0.05, enemy.death_duration), 0.0, 1.0)
			var ease_t: float = t * t
			var base_s: Vector3 = enemy.base_sprite_scale
			enemy.sprite.scale = Vector3(
				base_s.x * (1.0 + ease_t * 0.3),
				base_s.y * maxf(0.08, 1.0 - ease_t * 0.9),
				base_s.z
			)
			var hop: float = sin(t * PI) * 0.18 * (1.0 - t)
			enemy.sprite.position.y = enemy.base_sprite_pos.y * (1.0 - ease_t * 0.78) + hop
			var fade: float = clampf(1.0 - (t - 0.35) / 0.65, 0.0, 1.0)
			enemy.sprite.modulate = Color(
				lerpf(1.0, 0.3, t),
				lerpf(0.25, 0.05, t),
				lerpf(0.25, 0.05, t),
				fade
			)
		i -= 1

func _step_enemy(enemy: Enemy, player_pos: Vector3, player_health: HealthComponent, dt: float) -> void:
	var pos: Vector3 = enemy.global_position
	var dx: float = player_pos.x - pos.x
	var dz: float = player_pos.z - pos.z
	var dist_sq: float = dx * dx + dz * dz

	var rate: float = maxf(0.01, enemy.attack_rate * attack_rate_multiplier)
	var interval: float = 1.0 / rate
	enemy.cooldown_timer = minf(maxf(0.0, enemy.cooldown_timer - dt), interval)

	if enemy.state == Enemy.State.ATTACK:
		enemy.attack_timer -= dt
		if enemy.attack_timer > 0.0:
			return
		enemy.state = Enemy.State.IDLE
		_play_anim(enemy, &"idle")

	if dist_sq <= enemy.attack_range * enemy.attack_range:
		if enemy.cooldown_timer <= 0.0:
			enemy.state = Enemy.State.ATTACK
			enemy.attack_timer = minf(enemy.attack_duration, interval * 0.85)
			enemy.cooldown_timer = interval
			enemy.sprite.play(&"attack")
			_play_attack_sound_at_pos(enemy.global_position)
			if player_health != null:
				player_health.take_damage(enemy.damage)
		else:
			enemy.state = Enemy.State.IDLE
			_play_anim(enemy, &"idle")
		return

	if dist_sq <= enemy.aggro_range * enemy.aggro_range:
		enemy.state = Enemy.State.CHASE
		_play_anim(enemy, &"walking")
		var inv_dist: float = 1.0 / sqrt(dist_sq)
		var step: Vector3 = Vector3(dx * inv_dist, 0.0, dz * inv_dist) * (enemy.move_speed * dt)
		var col: KinematicCollision3D = enemy.move_and_collide(step)
		if col != null:
			enemy.move_and_collide(col.get_remainder().slide(col.get_normal()))
		return
	
	enemy.state = Enemy.State.IDLE
	_play_anim(enemy, &"idle")

func _reset() -> void:
	_enemies.clear()
	_dying.clear()
	_pools.clear()
	_cursor = 0

func _play_anim(enemy: Enemy, anim: StringName) -> void:
	if enemy.sprite.animation != anim or not enemy.sprite.is_playing():
		enemy.sprite.play(anim)

func _play_attack_sound_at_pos(global_pos: Vector3) -> void:
	AudioManager.play_world_sfx(global_pos, attack_sfx, 0.8, 1.0)
