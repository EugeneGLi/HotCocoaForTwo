class_name Knife
extends MovableObject

func _on_main_thingy_grab_item(info: bool, hand: Area2D) -> void:
	if hand != area2d:
		return
	isGrabbed = info
	if info:
		knife_hold_point.angular_velocity = 0
	chopped_this_contact.clear()
	knife_hold_point.gravity_scale = 0 if info else current_grav

@export var sharp_part : Area2D
@export var knife_hold_point : RigidBody2D
@export var knife_parts : Array[GrabbableRigidBody]
signal chop(to_cut: Ingredient)

var chopped_this_contact: Dictionary[int, bool] = {}

func _ready() -> void:
	super._ready()

func _input(event: InputEvent) -> void:
	if not event is InputEventMouseMotion or event.relative.is_zero_approx() or not isGrabbed:
		return

	var overlapping_chocolate: Dictionary[int, chocolate_bar] = {}
	for body: Node2D in sharp_part.get_overlapping_bodies():
		if not body.is_in_group("Choppable"):
			continue
		var chocolate := body.get_parent() as chocolate_bar
		if chocolate != null:
			overlapping_chocolate[chocolate.get_instance_id()] = chocolate

	for chocolate_id: int in chopped_this_contact.keys():
		if not overlapping_chocolate.has(chocolate_id):
			chopped_this_contact.erase(chocolate_id)

	for chocolate_id: int in overlapping_chocolate:
		if chopped_this_contact.has(chocolate_id):
			continue
		var chocolate: chocolate_bar = overlapping_chocolate[chocolate_id]
		if chocolate.chop():
			chopped_this_contact[chocolate_id] = true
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
