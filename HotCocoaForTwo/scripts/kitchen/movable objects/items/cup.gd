extends RigidBody2D

signal cup_filled()

var has_drink := false
var drink_name := ""
@onready var drink_fill: ColorRect = $DrinkFill
@onready var drink_label: Label = $DrinkLabel
@export var max_speed: float = 1250

var isGrabbed := false
var original_gravity: float

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	original_gravity = gravity_scale

func _physics_process(delta: float) -> void:
	# Follow the mouse while the player holds the cup
	if isGrabbed:
		var distance := get_global_mouse_position() - global_position
		linear_velocity = (distance / delta).limit_length(max_speed)
		angular_velocity = 0

func _on_body_entered(body: Node) -> void:
	if(body is Pot):
		var pot := body as Pot
		# Only a full pot can pour, and only into an empty cup
		if(body.is_full() and not has_drink):
			print("Drink Up!")
			pour_from(pot)

func pour_from(pot: Pot) -> void:
	# Ask the pot what drink it made and what color it is
	drink_name = pot.get_drink()
	drink_fill.color = pot.get_liquid_color()
	drink_fill.visible = true
	drink_label.text = drink_name
	has_drink = true
	%grabbable_collision.set_deferred("disabled", false) # can grab a filled cup
	pot.empty_pot() # the pot is empty after pouring
	print("You made: ", drink_name)
	cup_filled.emit()

##Empty the cup
func clear_cup() -> void:
	has_drink = false
	drink_name = ""
	drink_fill.visible = false
	drink_label.text = ""
	%grabbable_collision.set_deferred("disabled", true) # can't grab an empty cup

##Called by the hand when the player grabs or lets go of the cup
func _on_main_thingy_grab_item(info: bool, _node: Area2D) -> void:
	isGrabbed = info
	if info:
		gravity_scale = 0
	else:
		gravity_scale = original_gravity
