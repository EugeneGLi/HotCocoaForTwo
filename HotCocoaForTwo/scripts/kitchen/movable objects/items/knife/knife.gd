class_name Knife
extends MovableObject

func _on_main_thingy_grab_item(info: bool, hand: Area2D) -> void:
	if hand != area2d:
		return
	isGrabbed = info
	if info:
		knife_hold_point.angular_velocity = 0
	knife_hold_point.gravity_scale = 0 if info else current_grav

@export var sharp_part : Area2D
@export var knife_hold_point : RigidBody2D
@export var knife_parts : Array[GrabbableRigidBody]
signal chop(to_cut: Ingredient)

var swipe_active := false
var swipe_moved := false
var chopped_this_swipe: Dictionary[int, bool] = {}

func _ready() -> void:
	super._ready()
	sharp_part.connect("body_entered", chop_item)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if swipe_active and not event.relative.is_zero_approx():
			swipe_moved = true
			for body: Node2D in sharp_part.get_overlapping_bodies():
				chop_item(body)
		return
	if not event is InputEventMouseButton:
		return

	var mouse_button_event := event as InputEventMouseButton
	if mouse_button_event.button_index != MOUSE_BUTTON_RIGHT:
		return
	if mouse_button_event.pressed:
		swipe_active = isGrabbed
		swipe_moved = false
		chopped_this_swipe.clear()
	else:
		swipe_active = false
		swipe_moved = false

func try_chop(chocolate: chocolate_bar) -> bool:
	if not isGrabbed or not swipe_active or not swipe_moved \
	or not Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		return false

	var chocolate_id := chocolate.get_instance_id()
	if chopped_this_swipe.has(chocolate_id):
		return false
	chopped_this_swipe[chocolate_id] = true

	if not chocolate.chop():
		return false
	chop.emit(chocolate)
	return true

##Chops the item
##detects PhysicsBody2D nodes, and not Area2D nodes
func chop_item(body : Node2D) -> void:
	if not body.is_in_group("Choppable"):
		return
	var chocolate := body.get_parent() as chocolate_bar
	if chocolate != null:
		try_chop(chocolate)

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
