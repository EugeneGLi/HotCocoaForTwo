extends Node2D

var isGrabbed =false
var _temperature = 0;
signal temp_change(new_temp: float)
@export var maxlimit : float = 1.75 * PI

# Called when the node enters the scene tree for the first time.
func _on_main_thingy_grab_item(info: bool, hand: Area2D) -> void:
	isGrabbed = info
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
var stopped_moving = false
func _process(delta: float) -> void:
	if !isGrabbed: return
	_temperature = roundf(remap(rotation, 0, maxlimit, 0, 100));
	temp_change.emit(_temperature)
	var angle = (position.angle_to(get_local_mouse_position()))
	if(_temperature >= 100  || is_equal_approx(_temperature, 100)):
		rotation = maxlimit
		_temperature = 100
		if(angle > 0):
			return
	elif(_temperature <= 0 || is_equal_approx(_temperature, 0)):
		rotation = 0
		_temperature = 0
		if(angle < 0):
			return
	rotate(angle)
