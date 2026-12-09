extends GrabbableRigidBody
func reset_position() -> void:
	var knife = get_parent() as Knife
	knife.reset_position()
