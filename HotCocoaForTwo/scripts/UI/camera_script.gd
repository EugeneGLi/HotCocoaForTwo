class_name KitchenCamera
extends Node2D
@export var rb : RigidBody2D
@export_group("Camera")
@export_range(0.05, 1.0, 0.05, "prefer_slider") var damping: float = 1.0
@export_range(0.5,2.0,0.1) var sensitivity: float = 1.0
@export var ignore_velocity: float = 10

@export var bound_size: float = 1919.0
enum state {MOVING,STOP_LEFT, STOP_RIGHT}

var offset: float
var originY: float
func _ready() -> void:
	originY = rb.position.y
	%bounds.shape.size.x = bound_size
	rb.physics_material_override.friction = damping
	var bounds : RectangleShape2D = %bounds.shape
	offset = bounds.size.x / 2
	%right_bound.position.x = %bounds.position.x + offset
	%left_bound.position.x = %bounds.position.x - offset
var move_cam: bool = false
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("Move_Camera"):
		move_cam = true
	elif event.is_action_released("Move_Camera"):
		move_cam = false

func _physics_process(delta: float) -> void:
	right_click_drag(delta)
	if(!is_equal_approx(roundf(rb.position.y),roundf(originY))):
		rb.position = Vector2(clampf(rb.position.x, -offset, offset), originY)

func right_click_drag(delta: float) -> void:
	var velocity : float
	var mouse_velocity: float = Input.get_last_mouse_screen_velocity().x
	if move_cam and abs(mouse_velocity) > ignore_velocity:
		velocity =  (mouse_velocity * delta * sensitivity)
	else:
		velocity = move_toward(velocity, 0, delta * 0.1)
	rb.linear_velocity.x -= velocity
