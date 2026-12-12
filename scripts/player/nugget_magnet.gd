class_name NuggetMagnet
extends Area3D

signal nugget_detected(nugget)

func _physics_process(delta: float) -> void:
	for body in get_overlapping_areas():
		if !(body is Nugget): continue
		
		nugget_detected.emit(body)
