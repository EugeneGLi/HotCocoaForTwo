extends RigidBody2D

signal cup_filled()

var has_drink := false
var drink_name := ""
@onready var drink_fill: ColorRect = $DrinkFill
@onready var drink_label: Label = $DrinkLabel

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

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
	pot.empty_pot() # the pot is empty after pouring
	print("You made: ", drink_name)
	cup_filled.emit()

##Empty the cup
func clear_cup() -> void:
	has_drink = false
	drink_name = ""
	drink_fill.visible = false
	drink_label.text = ""
