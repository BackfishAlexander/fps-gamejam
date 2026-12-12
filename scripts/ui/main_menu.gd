extends Control

@onready var play_button: Button = $Play


func _ready() -> void:
	play_button.grab_focus()

func _on_play_pressed() -> void:
	get_tree().change_scene_to_file("res://main_scene.tscn")
