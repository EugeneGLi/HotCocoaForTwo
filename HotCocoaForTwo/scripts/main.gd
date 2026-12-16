extends Node2D

func _ready() -> void:
	GlobalItemsDirectory.refresh()
func _on_area_body_entered(body: Node2D) -> void:
	##detects rigidbody, some grab some metadata.
	##all movable rigidbodies have metadata that contains the node that holds
	##the MovableObject script
	
	var ingredient := body.get_parent() as Ingredient
	if ingredient != null:
		ingredient.respawn()
	elif body.has_method("reset_position"):
		body.reset_position()
	else:
		push_error("%s's %s fell off the map and does not have implementation to reset its position" % [body.get_parent(),body.name])
