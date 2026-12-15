##The end screen that shows when the player wins
extends CanvasLayer

##The scene the Main Menu button goes to
@export_file_path() var main_menu_scene: String = "res://scenes/start_screen.tscn"

@onready var play_again_button: Button = %PlayAgainButton
@onready var main_menu_button: Button = %MainMenuButton

func _ready() -> void:
	visible = false # the menu is hidden until the player wins
	play_again_button.pressed.connect(play_again)
	main_menu_button.pressed.connect(main_menu)

##Called by the plate (countertop) when two full cups are served
func show_end_screen() -> void:
	visible = true
	get_tree().paused = true # freeze the kitchen behind the screen

##Ignore Escape while this screen is up (so the pause menu doesn't open)
func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()

func play_again() -> void:
	Sfx.play("click")
	get_tree().paused = false # un pause
	get_tree().reload_current_scene() # restart the kitchen

func main_menu() -> void:
	Sfx.play("click")
	get_tree().paused = false # un pause
	get_tree().change_scene_to_file(main_menu_scene)
