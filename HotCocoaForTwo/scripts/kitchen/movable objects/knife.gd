class_name Knife
extends MovableObject

func handle_grabbed(_delta: float) -> void:
	if isGrabbed:
			var destination := get_local_mouse_position()
			var current := rigidBody.position
			var distance := destination - current
			#print(str(destination) + " + " + str(current) + " = " + str(distance))
			rigidBody.linear_velocity = (distance / _delta).limit_length(max_speed)
			rigidBody.angular_velocity = move_toward(rigidBody.angular_velocity, 0.0, angular_damping * _delta * 10.0)
func _on_main_thingy_grab_item(info: bool, hand: Area2D) -> void:
	if hand != area2d:
		return
	isGrabbed = info
	if info:
		rigidBody.angular_velocity = 0
	rigidBody.gravity_scale = 0 if info else current_grav

@export var sharp_part : Node2D
signal chop(to_cut: Ingredient)
func _ready() -> void:
	super._ready()
	sharp_part.connect("body_entered", chop_item)

##Chops the item
##detects PhysicsBody2D nodes, and not Area2D nodes
func chop_item(body : Node2D) -> void:
	#print(body)
	if not body.is_in_group("Choppable"):
		return

	var chocolate := body.get_parent() as chocolate_bar
	if chocolate != null and chocolate.chop():
		print("chop!")
		chop.emit(chocolate)
