extends RigidBody2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

signal cup_filled()
func _on_body_entered(body: Node) -> void:
	if(body is Pot):
		print("Drink Up!")
		cup_filled.emit()
