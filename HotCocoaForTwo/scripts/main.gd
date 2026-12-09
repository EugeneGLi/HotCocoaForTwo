extends Node2D


func _on_area_body_entered(body: Node2D) -> void:
	##detects rigidbody, some grab some metadata.
	##all movable rigidbodies have metadata that contains the node that holds
	##the MovableObject script
	
	if body is GrabbableRigidBody:
		body.reset_position()
	else:
		push_error("wtf? some non-movable object fell off the map")
