extends Area2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


<<<<<<< Updated upstream
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


=======
>>>>>>> Stashed changes
func _on_body_exited(body: Node2D) -> void:
	print(body)
	if(body != RigidBody2D):
		return
	
	while(body != null or !body.has_method("reset_position")):
		body = body.get_parent()
	if(body == null):
		return
	body.reset_position()
	print(body.position)
