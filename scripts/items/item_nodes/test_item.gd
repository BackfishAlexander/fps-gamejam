extends ItemNode

func _apply_effect() -> void:
	FPSController.instance.inventory.hand_used.connect(_do_whatever)

# Obviously a placeholder name haha
func _do_whatever() -> void:
	if stack_count <= 1:
		FPSController.instance.velocity.y = FPSController.instance.jump_velocity
	
	print(stack_count)
