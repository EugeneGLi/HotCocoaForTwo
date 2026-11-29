extends Node2D
@export var rb : RigidBody2D
@export_range(0.05, 1.0, 0.05, "prefer_slider") var camera_damping: float = 1.0
@export_range(0.5,2.0,0.1) var camera_sensitivity: float = 1.0
@export var camera_ignore_velocity: float = 10
func _ready() -> void:
	rb.physics_material_override.friction = camera_damping
var move_cam: bool = false
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("Move_Camera"):
		move_cam = true
	elif event.is_action_released("Move_Camera"):
		move_cam = false

func _physics_process(delta: float) -> void:
	var velocity : float
	var mouse_velocity: float = Input.get_last_mouse_screen_velocity().x
	if move_cam and abs(mouse_velocity) > camera_ignore_velocity:
		velocity =  (mouse_velocity * delta * camera_sensitivity)
	else:
		velocity = move_toward(velocity, 0, delta * 0.1)
	rb.linear_velocity.x -= velocity
