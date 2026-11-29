class_name Knife
extends Ingredient

@export var sharp_part : Node2D
signal chop(to_cut: Ingredient)
func _ready() -> void:
	super._ready()
	sharp_part.connect("body_entered", chop_item)

##Chops the item
##detects PhysicsBody2D nodes, and not Area2D nodes
func chop_item(body : Node2D) -> void:
	#print(body)
	if(body.is_in_group("Choppable")):
		print("chop!")
		chop.emit(body)
