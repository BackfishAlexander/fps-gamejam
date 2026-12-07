class_name ItemResource
extends Resource

@export var item_name: String
@export var item_description: String
@export var item_sprite: Texture
@export var item_node: PackedScene

@export_group("Stats")
@export var stat_upgrades: Array[StatUpgrade]
