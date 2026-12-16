extends Node2D

func _ready() -> void:
	GlobalItemsDirectory.refresh()
func _on_area_body_entered(body: Node2D) -> void:
	##detects rigidbody, some grab some metadata.
	##all movable rigidbodies have metadata that contains the node that holds
	##the MovableObject script
	
	if body.has_method("reset_position"):
		body.reset_position()
		$Areas/Storage/FridgeDoor._fridge_enter_helper(body)
		var fridge_state = $Areas/Storage/FridgeDoor.is_open
		var method_string := "_on_toggle_door"
		$Areas/Storage/FridgeDoor.call_deferred(method_string, fridge_state)
	else:
		push_error("%s's %s fell off the map and does not have implementation to reset its position" % [body.get_parent(),body.name])
