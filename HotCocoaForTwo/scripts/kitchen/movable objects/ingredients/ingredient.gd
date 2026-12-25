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
	super._on_main_thingy_grab_item(info,hand)
	if !info:
		ingredient_released.emit(grabbable_area, self)

var is_used: bool = false

# Called by the pot when it accepts this ingredient
func use_up() -> void:
	respawn()

# Put the ingredient back at its starting position
func respawn() -> void:
	var body := rigidBody as GrabbableRigidBody
	body.sleeping = false
	body.reset_position()
	isGrabbed = false
	is_used = false

func _to_string() -> String:
	return str(Type.keys()[type])
