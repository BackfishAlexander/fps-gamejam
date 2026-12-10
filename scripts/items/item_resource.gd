@tool
class_name ItemResource
extends Resource

@export var item_name: String
@export var item_description: String
@export var item_sprite: Texture:
	set(value):
		item_sprite = value
		emit_changed()
@export var item_node: PackedScene

@export_group("Rune Art")
@export var use_rune_slate: bool = true:
	set(value):
		use_rune_slate = value
		emit_changed()
@export var rune_color: Color = Color(0.22, 0.82, 1.0, 1.0):
	set(value):
		rune_color = value
		emit_changed()

@export_group("Stats")
@export var stat_upgrades: Array[StatUpgrade]
