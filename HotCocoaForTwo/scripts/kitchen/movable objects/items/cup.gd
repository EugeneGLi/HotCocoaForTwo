extends MovableObject

signal cup_filled()

var has_drink := false
var drink_name := ""
@onready var drink_layers: Node2D = $DrinkLayers # the drink sprites
@onready var drink_label: Label = $DrinkLabel

##Which sprites each drink shows
const DRINK_LAYERS: Dictionary = {
	"Traditional Hot Chocolate": ["CupCocoa", "CupMarshmallows"],
	"Hot Chocolate": ["CupCocoa"],
	"Chocolate Chocolate": ["CupCocoa"],
	"Marshmallow Soup": ["CupMarshmallows"],
	"Hot Milk": ["CupCocoa"], # no milk picture yet
	"Mystery Brew": ["CupCocoa"], # no mystery picture yet
}
##Sprites that show for every drink
const ALWAYS_SHOWN: Array = ["CupBack", "CupFront"]

func handle_grabbed(delta: float) -> void:
	# Follow the mouse while the player holds the cup
	if isGrabbed:
		var distance := get_global_mouse_position() - global_position
		rigidBody.linear_velocity = (distance / delta).limit_length(max_speed)
		rigidBody.angular_velocity = 0

func _on_body_entered(body: Node) -> void:
	if(body is Pot):
		var pot := body as Pot
		# Only a full pot can pour, and only into an empty cup
		if(body.is_full() and not has_drink):
			rigidBody.angular_damp  = 31
			print("Drink Up!")
			pour_from(pot)
			Sfx.play("slurp")

func pour_from(pot: Pot) -> void:
	# Ask the pot what drink it made and what color it is
	drink_name = pot.get_drink()
	show_drink(drink_name)
	drink_label.text = drink_name
	has_drink = true
	pot.empty_pot() # the pot is empty after pouring
	print("You made: ", drink_name)
	cup_filled.emit()

##Show only the sprites this drink needs
func show_drink(drink: String) -> void:
	var wanted: Array = DRINK_LAYERS.get(drink, ["CupCocoa"]) # unknown drink = cocoa
	for layer in drink_layers.get_children():
		layer.visible = wanted.has(layer.name) or ALWAYS_SHOWN.has(layer.name)
	drink_layers.visible = true
	set_drink_alpha(1.0)

##0 = invisible drink, 1 = full drink. The sink uses this to fade it out
func set_drink_alpha(alpha: float) -> void:
	drink_layers.modulate.a = alpha

##Empty the cup
func clear_cup() -> void:
	has_drink = false
	drink_name = ""
	drink_layers.visible = false
	drink_label.text = ""

##Called by the hand when the player grabs or lets go of the cup
func _on_main_thingy_grab_item(info: bool, _node: Area2D) -> void:
	isGrabbed = info
	if info:
		rigidBody.gravity_scale = 0
	else:
		rigidBody.gravity_scale = current_grav
var reset_requested := false
func _integrate_forces(state: PhysicsDirectBodyState2D) -> void:
	if reset_requested:
		reset_requested = false
		state.transform = Transform2D(0.0,original_pos)
		state.linear_velocity = Vector2()
		state.angular_velocity = 0.0

func reset_position() -> void:
	reset_requested = true
