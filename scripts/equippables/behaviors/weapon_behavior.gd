class_name WeaponBehavior
extends EquippableBehavior

var weapon_data: WeaponData


func setup(item_data: EquippableData, initial_uses: int = -2) -> void:
	super.setup(item_data, initial_uses)
	weapon_data = item_data as WeaponData


func get_damage() -> float:
	if weapon_data == null:
		return 0.0
	return maxf(0.0, StatManager.get_stat(Stat.Id.DAMAGE, weapon_data.damage))


func get_fire_rate() -> float:
	if weapon_data == null:
		return 1.0
	return maxf(0.01, StatManager.get_stat(Stat.Id.FIRE_RATE, weapon_data.fire_rate))


func get_projectile_speed() -> float:
	if weapon_data == null:
		return 0.0
	return maxf(0.0, StatManager.get_stat(Stat.Id.PROJECTILE_SPEED, weapon_data.projectile_speed))


func get_cooldown(_ctx: EquippableContext) -> float:
	if weapon_data == null:
		return 0.0
	return 1.0 / get_fire_rate()


func get_use_anim_speed_scale(ctx: EquippableContext) -> float:
	if data == null or data.use_anim == null:
		return 1.0
	var cooldown := get_cooldown(ctx)
	var duration := data.use_anim.get_duration()
	if cooldown > 0.0 and duration > cooldown:
		return duration / cooldown
	return 1.0


func on_action_frame(ctx: EquippableContext) -> void:
	fire(ctx)


func fire(ctx: EquippableContext) -> void:
	spawn_projectile(ctx, ctx.get_aim_origin(), ctx.get_aim_direction())


func spawn_projectile(_ctx: EquippableContext, origin: Vector3, direction: Vector3) -> Projectile:
	if weapon_data == null or weapon_data.projectile_body == null:
		return null
	var projectile := Scenes.PROJECTILE.instantiate() as Projectile
	if projectile == null:
		return null
	var body := weapon_data.projectile_body.instantiate()
	if body is not ProjectileBody:
		body.queue_free()
		projectile.queue_free()
		return null
	projectile.add_child(body)
	for modifier_scene in weapon_data.projectile_modifiers:
		if modifier_scene == null:
			continue
		var modifier := modifier_scene.instantiate()
		if modifier is ProjectileModifier:
			projectile.add_child(modifier)
		else:
			modifier.queue_free()
	var props := create_projectile_props(direction)
	projectile.initialize(props)
	props.free()
	ProjectileManager.spawn_projectile(projectile, origin)
	return projectile


func create_projectile_props(direction: Vector3) -> ProjectileProps:
	var props := ProjectileProps.new()
	props.direction = direction.normalized()
	props.speed = get_projectile_speed()
	props.damage = get_damage()
	props.is_friendly = true
	props.lifetime_seconds = weapon_data.projectile_lifetime
	return props
