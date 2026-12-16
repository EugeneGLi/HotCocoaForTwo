class_name GrabbableRigidBody
extends RigidBody2D

@warning_ignore("unused_signal")
signal position_reset

var reset_requested := false
var original_position : Vector2


func _ready() -> void:
	original_position = global_position

func _integrate_forces(state: PhysicsDirectBodyState2D) -> void:
	if reset_requested:
		reset_requested = false
		state.transform = Transform2D(0.0,original_position)
		state.linear_velocity = Vector2()
		state.angular_velocity = 0.0
		call_deferred("emit_signal", "position_reset")

func reset_position() -> void:
	reset_requested = true
