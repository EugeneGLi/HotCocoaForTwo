class_name KitchenCamera
extends Node2D
@export var rb : RigidBody2D
@export_group("Camera")
@export_range(0.05, 1.0, 0.05, "prefer_slider") var damping: float = 1.0
@export_range(0.5,2.0,0.1) var sensitivity: float = 1.0
@export var ignore_velocity: float = 10
@export var movement_amount = 15;

@export var bound_size : float = 4200.0
@export var left_bound : Node2D
@export var right_bound : Node2D


enum state {MOVING,STOP_LEFT, STOP_RIGHT}

var offset: float
var originY: float
func _ready() -> void:
	originY = rb.position.y
	if left_bound != null and right_bound != null:
		%bounds.shape.size.x = abs(left_bound.global_position.x) + \
		abs(right_bound.global_position.x)

	else:
		%bounds.shape.size.x = bound_size
	rb.physics_material_override.friction = damping
	var bounds : RectangleShape2D = %bounds.shape
	offset = bounds.size.x / 2
	%right_bound.position.x = %bounds.position.x + offset
	%left_bound.position.x = %bounds.position.x - offset
	
	rb.position.x = %left_bound.position.x
var move_cam: bool = false
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("Move_Camera"):
		move_cam = true
	elif event.is_action_released("Move_Camera"):
		move_cam = false
	

func _physics_process(delta: float) -> void:
	rb.rotation = 0;
	var hand_velocity := right_click_drag(delta)
	var input_velocity := handle_movement_input();

	
	
	rb.linear_velocity.x += input_velocity;
	rb.linear_velocity.x -= hand_velocity
	
	if(is_out_of_bounds()):
		print("camera out of bounds, resetting position")
		rb.linear_velocity = Vector2()
		rb.position = Vector2(clampf(rb.position.x, -offset + 50, offset - 50), originY)
func is_out_of_bounds() -> bool:
	return !is_equal_approx(roundf(rb.position.y),roundf(originY))
func right_click_drag(delta: float) -> float:
	var velocity : float
	var mouse_velocity: float = Input.get_last_mouse_screen_velocity().x
	if move_cam and abs(mouse_velocity) > ignore_velocity:
		velocity =  (mouse_velocity * delta * sensitivity)
	else:
		velocity = move_toward(velocity, 0, delta * 0.1)
	
	return velocity

func handle_movement_input() -> float:
	var input_velocity = 0.0;
	if(Input.is_action_pressed("ui_left")):
		input_velocity -= (movement_amount * sensitivity);
	if(Input.is_action_pressed("ui_right")):
		input_velocity += (movement_amount * sensitivity);
	return input_velocity;
