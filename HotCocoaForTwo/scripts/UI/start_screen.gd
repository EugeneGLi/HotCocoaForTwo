extends Node2D

const NEXT_SCENE: PackedScene = preload("res://scenes/main.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func _on_start_pressed() -> void:
	if(NEXT_SCENE != null):
		Sfx.play("page")
		get_tree().change_scene_to_packed(NEXT_SCENE)

func _on_quit_pressed() -> void:
	get_tree().quit()
