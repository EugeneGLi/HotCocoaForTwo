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
	assert(rigidBody is GrabbableRigidBody, "ingredients must have an attached GrabbableRigidBody")
	super._ready()
	mass = rigidBody.mass
@export var type: Type = Type.CHOCOLATE
@export var main_color: Color
@export var melting_point: float = 50.0

func _on_main_thingy_grab_item(info: bool, hand: Area2D) -> void:
	if hand != area2d:
		return
	isGrabbed = info
	if info:
		#rigidBody.angular_velocity = 0
		rigidBody.position = get_local_mouse_position()
	else:
		ingredient_released.emit(grabbable_area, self)
	rigidBody.gravity_scale = 0 if info else current_grav

# Used to stop the pot from counting the ingredient that was just dropped, twice
var is_used: bool = false

# Called by the pot when it accepts this ingredient
func use_up() -> void:
	respawn()

# Put the ingredient back at its starting position
func respawn() -> void:
	var body := rigidBody as GrabbableRigidBody
	body.sleeping = false
	body.gravity_scale = current_grav
	body.reset_position()
	isGrabbed = false
	is_used = false

func _to_string() -> String:
	return str(Type.keys()[type])
