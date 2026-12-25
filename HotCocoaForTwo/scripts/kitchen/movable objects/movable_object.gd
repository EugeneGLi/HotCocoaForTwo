
##abstract class describing a movable object
##this includes foodstuffs and any other objects that would behave similarly when picked up
@abstract class_name MovableObject
extends Node2D
var original_pos: Vector2
##The main variable that determines whether or not is in the grabbed state.

##variable determining if the rigidbody is grabbed or not
##by the player
var isGrabbed = false;
##currently no implementation
var toFollow: Node2D
##the area that is grabbable by the player
@export var area2d : Area2D

##sprite that visually represents the object
@export var sprite : Sprite2D

@export_group("RigidBody")
@export_custom(PROPERTY_HINT_GROUP_ENABLE, "") var rigidbody_enabled: bool = true
##the rigidbody determining physical processes
@export var rigidBody : RigidBody2D

@export_subgroup("RigidBody Properties")
##the maximum at which the object's linear velocity can be,
##meant to limit its speed to prevent loss of visual clarity
@export var max_speed : float = 1250
##the max limit????
@export var max_offset : float = 100
##angular damping for the rigidbody
@export var angular_damping := 8.0

var current_grav
##determines if the current assigned rigibody
##has the custom GrabbableRigidBody script attached
var has_custom_rigidbody := false
func _ready() -> void:
	if rigidbody_enabled : current_grav = rigidBody.gravity_scale
	original_pos = rigidBody.global_position if rigidbody_enabled else global_position
func handle_grabbed(_delta: float) -> void:
	if isGrabbed and toFollow != null:
		var destination : Vector2 = toFollow.hand.global_position
		var current := rigidBody.global_position
		var distance := destination - current
		rigidBody.linear_velocity = (distance / _delta).limit_length(max_speed)
		rigidBody.angular_velocity = move_toward(rigidBody.angular_velocity, 0.0, angular_damping * _delta * 10.0)

func _on_main_thingy_grab_item(info: bool, hand: Area2D) -> void:
	if hand != area2d:
		return
	isGrabbed = info
	toFollow = GlobalItemsDirectory.Hand_node if info else null
	if info:
		rigidBody.position = get_local_mouse_position()
	rigidBody.gravity_scale = 0 if info else current_grav

# To add a new ingredient kind type a new name inside the { } below
# Make sure to add the name at the end of the list and add a color for it in pot.gd
func _physics_process(delta: float) -> void:
	if rigidbody_enabled : handle_grabbed(delta)


func _set_outline(state: bool):
	if(sprite == null or sprite.material == null):
		return
	var mat: ShaderMaterial = sprite.material as ShaderMaterial
	mat.set_shader_parameter("active", state)
