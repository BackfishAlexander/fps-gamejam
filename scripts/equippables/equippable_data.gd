class_name EquippableData
extends Resource

@export_group("Identity")
@export var id: StringName = &""
@export var display_name := ""
@export var behavior_script: Script

@export_group("Animations")
@export var idle_anim: SpriteSheetAnim
@export var use_anim: SpriteSheetAnim
@export var alt_use_anim: SpriteSheetAnim
@export var equip_anim: SpriteSheetAnim

@export_group("Usage")
@export var can_hold_use := false
@export var max_uses := -1
@export var consume_on_empty := false

@export_group("World Pickup")
@export var world_mesh: Mesh
@export var placeholder_color := Color(0.5, 0.5, 0.5, 1.0)
@export var placeholder_size := Vector3(0.35, 0.35, 0.35)
@export var pickup_box_size := Vector3(0.7, 0.7, 0.7)

@export_group("Audio")
@export var use_sfx: AudioStream
@export var equip_sfx: AudioStream
@export var drop_sfx: AudioStream
@export var random_pitch_offset: float = 0.0


func create_default_behavior() -> EquippableBehavior:
	return EquippableBehavior.new()
