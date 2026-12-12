##Pause menu, press the 'ESCAPE' key to pause, then click Resume or go to the Main Menu
extends CanvasLayer

##The scene the Main Menu button goes to
@export_file_path() var main_menu_scene: String = "res://scenes/start_screen.tscn"

@onready var resume_button: Button = %ResumeButton
@onready var main_menu_button: Button = %MainMenuButton

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	visible = false # the menu is hidden until the player pauses
	resume_button.pressed.connect(resume)
	main_menu_button.pressed.connect(main_menu)

##Escape pauses, pressing it again resumes
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if visible:
			resume()
		else:
			pause()

func pause() -> void:
	get_tree().paused = true # pause
	visible = true
	Sfx.play("page")

func resume() -> void:
	get_tree().paused = false # un pause
	visible = false
	Sfx.play("page")

func main_menu() -> void:
	get_tree().paused = false # un pause
	get_tree().change_scene_to_file(main_menu_scene)
	Sfx.play("page")
