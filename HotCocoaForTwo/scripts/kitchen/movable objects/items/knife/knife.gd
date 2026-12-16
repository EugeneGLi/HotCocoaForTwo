class_name Knife
extends MovableObject

func _on_main_thingy_grab_item(info: bool, hand: Area2D) -> void:
	if hand != area2d:
		return
	isGrabbed = info
	if info:
		knife_hold_point.angular_velocity = 0
	knife_hold_point.gravity_scale = 0 if info else current_grav

@export var sharp_part : Node2D
@export var knife_hold_point : RigidBody2D
@export var knife_parts : Array[GrabbableRigidBody]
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

var count := 0
func reset_position() -> void:
	count+=1
	if(count==2):
		count = 0
		for part in knife_parts:
			part.reset_requested = true

func handle_grabbed(_delta: float) -> void:
	if isGrabbed:
		var destination := get_global_mouse_position()
		var current := knife_hold_point.global_position
		var distance := destination - current
		knife_hold_point.linear_velocity = (distance / _delta).limit_length(max_speed)
		knife_hold_point.angular_velocity = move_toward(knife_hold_point.angular_velocity, 0.0, angular_damping * _delta * 10.0)
