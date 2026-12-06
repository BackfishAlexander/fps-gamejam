extends Node

func play_world_sfx(
	global_position: Vector3,
	soundeffect: AudioStream,
	min_pitch: float = 1.0,
	max_pitch: float = 1.0
):
	var audio_player: AudioStreamPlayer3D = AudioStreamPlayer3D.new()
	get_tree().current_scene.add_child(audio_player)
	
	audio_player.stream = soundeffect
	audio_player.global_position = global_position
	audio_player.pitch_scale = randf_range(min_pitch, max_pitch)
	audio_player.finished.connect(func(): audio_player.queue_free())
	
	audio_player.play()
