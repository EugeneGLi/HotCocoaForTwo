extends Area2D

##How much bigger the note gets when the mouse is over it
@export var hover_scale: float = 1.08
@onready var sprite: Sprite2D = $Sprite2D
@onready var collisionarea: CollisionShape2D = $CollisionShape2D
var normal_scale: Vector2

func _ready() -> void:
	normal_scale = sprite.scale
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)

##Runs for every mouse event over the note
func _input_event(_viewport: Viewport, event: InputEvent, _shape_idx: int) -> void:
	if event.is_action_pressed("Grab"):
		var menu := get_tree().get_first_node_in_group("note_menu")
		if menu:
			menu.open()
			sprite.material.set_shader_parameter("width", 0.0)
			sprite.material.set_shader_parameter("highlight", false)


func _on_mouse_entered() -> void:
	sprite.scale = normal_scale * hover_scale # sticky note grows

func _on_mouse_exited() -> void:
	sprite.scale = normal_scale # back to normal


func _on_fridge_door_toggle_door(state: bool) -> void:
	visible = !state
	collisionarea.disabled = state
