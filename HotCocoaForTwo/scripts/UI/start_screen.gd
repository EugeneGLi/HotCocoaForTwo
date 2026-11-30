extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.



@export_file_path() var start
func _on_start_pressed() -> void:
	if(start != null):
		get_tree().change_scene_to_file(start)


func _on_quit_pressed() -> void:
	get_tree().quit()
