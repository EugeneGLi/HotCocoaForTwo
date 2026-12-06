extends Node2D

@export var scene : PackedScene
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		var child_node =  scene.instantiate() as Ingredient
		child_node.position = Vector2(0,-200)
		add_child(child_node)
		
