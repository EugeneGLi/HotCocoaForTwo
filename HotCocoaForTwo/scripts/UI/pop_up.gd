extends ColorRect
@warning_ignore("unused_parameter")
func _input(event: InputEvent) -> void:
	if Input.is_anything_pressed() or Input.is_action_just_pressed("Grab"):
		queue_free()
