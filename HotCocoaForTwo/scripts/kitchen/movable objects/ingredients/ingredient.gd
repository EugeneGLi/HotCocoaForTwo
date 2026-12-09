##ingredients that are added to the pot
##this class describes the general ingredient, and is
##non-specific.
class_name Ingredient
extends MovableObject

enum Type { CHOCOLATE, MILK, MARSHMALLOW }
var mass: float
#signal ingredient_grabbed(area: Area2D)
signal ingredient_released(area: Area2D, ingredient: Ingredient)
@export var grabbable_area : Area2D = null
func _ready() -> void:
	super._ready()
	mass = rigidBody.mass
@export var type: Type = Type.CHOCOLATE
@export var main_color: Color
@export var melting_point: float = 50.0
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
		rigidBody.position = get_local_mouse_position()
	else:
		ingredient_released.emit(grabbable_area, self)
	rigidBody.gravity_scale = 0 if info else current_grav

# Used to stop the pot from counting the ingredient that was just dropped, twice
var is_used: bool = false

# Called by the pot when it accepts this ingredient
func use_up() -> void:
	is_used = true
	queue_free() # delete this node 

func _to_string() -> String:
	return str(Type.keys()[type])
