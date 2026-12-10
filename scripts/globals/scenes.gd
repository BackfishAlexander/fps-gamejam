# Decided to create a global scenes script instead of preload everywhere
extends Node

const PROJECTILE: PackedScene = preload("res://scenes/projectiles/projectile.tscn")
const ITEM_PICKUP: PackedScene = preload("res://scenes/item_pickup.tscn")
const EQUIPPABLE_PICKUP: PackedScene = preload("res://scenes/equippable_pickup.tscn")
const ENEMY_GOBLIN: PackedScene = preload("res://scenes/enemies/goblin.tscn")

# ProjectileModifiers in here for now as well, can move to a separate script later
const MODIFIER_STANDING_STILL: PackedScene = preload("res://scenes/projectiles/projectile_modifiers/standing_still.tscn")
const MODIFIER_CAN_REPEATEDLY_HIT: PackedScene = preload("res://scenes/projectiles/projectile_modifiers/can_repeatedly_hit.tscn")
const MODIFIER_MORE_DAMAGE_SPEED_OVER_TIME: PackedScene = preload("res://scenes/projectiles/projectile_modifiers/speed_damage_over_time.tscn")
const MODIFIER_PIERCE_RICOCHET: PackedScene = preload("res://scenes/projectiles/projectile_modifiers/pierce_ricochet.tscn")
const MODIFIER_RICOCHET_OFF_WALLS: PackedScene = preload("res://scenes/projectiles/projectile_modifiers/ricochet_off_walls.tscn")
