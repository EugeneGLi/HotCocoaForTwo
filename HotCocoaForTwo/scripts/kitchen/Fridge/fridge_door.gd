extends MovableObject

var left_limit : float
var right_limit : float
var door_handle : Sprite2D
func _ready() -> void:
	var door_handle = $DoorHandle
	left_limit = door_handle.position.x
	right_limit = $RightLimit.position.x
func _on_main_thingy_grab_item(info: bool, hand: Area2D) -> void:
	if area2d != hand:
		return
	isGrabbed = info

func _physics_process(delta: float) -> void:
	if isGrabbed:
		$DoorHandle.position.x = get_local_mouse_position().x 
		
		print("%.2f, %.2f" % [$DoorHandle.position.x , left_limit])
		if($DoorHandle.position.x < left_limit):
			$DoorHandle.position.x = left_limit
		elif $DoorHandle.position.x > right_limit:
			$DoorHandle.position.x = right_limit
