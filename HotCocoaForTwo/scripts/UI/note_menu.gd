##The instructions menu that opens when the sticky note is clicked
extends CanvasLayer

@onready var close_button: Button = %CloseButton

func _ready() -> void:
	visible = false # hidden until the sticky note is clicked
	add_to_group("note_menu")
	close_button.pressed.connect(close)

func open() -> void:
	visible = true
	get_tree().paused = true # freeze the kitchen while reading
	Sfx.play("page")

func close() -> void:
	visible = false
	get_tree().paused = false # un pause
	Sfx.play("page")

##Escape closes the menu and stops the pause menu from also opening
func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()
