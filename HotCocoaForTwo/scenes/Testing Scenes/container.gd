extends Sprite2D


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	rotation = move_toward(rotation,2 * PI * %VSlider.value, delta * 10);
