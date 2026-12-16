class_name Fridge
extends MovableObject

var left_limit : float
var right_limit : float
##This is the shape that blocks interactions
@export var collision_shape : CollisionShape2D
##closed door sprite
@export var door_close : Sprite2D
##open door sprite
@export var door_open : Sprite2D
@export var right__limit : Node2D
@export var open_door_handle : AtlasTexture
@export var fridge_area : Area2D
var close_door_handle : Texture2D
var position_x : float
@export var stored_ingredients : Node2D
signal toggle_door(state: bool)
var is_open := false
func _ready() -> void:
	close_door_handle = sprite.texture
	toggle_door.emit(is_open)
	left_limit = sprite.position.x
	position_x = sprite.position.x
	stored_ingredients = $StoredIngredients
func _on_main_thingy_grab_item(info: bool, hand: Area2D) -> void:
	if area2d != hand:
		return
	isGrabbed = info

@warning_ignore("unused_parameter")
func _physics_process(delta: float) -> void:
	if isGrabbed:
		position_x = get_local_mouse_position().x 
		right_limit = right__limit.position.x
		sprite.position.x = position_x
		var switchpoint = (right_limit + left_limit) / 2
		switchpoint += -100 if is_open else 100
		if(position_x < switchpoint):
			case_left()
		elif position_x > switchpoint:
			case_right()
		else:
			var velocity = Input.get_last_mouse_velocity()
			if velocity.x > 0: #positive ->
				case_right()
			elif velocity.x < 0: # <- negative
				case_left()

func case_left() -> void:
	if is_open:
		toggle_door.emit(false)
	is_open = false
	sprite.position.x = left_limit
func case_right() -> void:
	if not is_open:
		toggle_door.emit(true)
	is_open = true
	sprite.position.x = right_limit

var items_in_fridge := []
func _on_toggle_door(state: bool) -> void:
	#collision_shape.disabled = state
	door_close.visible = !state
	door_open.visible = state
	if state: # open
		move_child(sprite,1)
		sprite.texture = open_door_handle
	else: # close
		move_child(sprite,4)
		sprite.texture = close_door_handle
		for node in stored_ingredients.get_children():
			if node is MovableObject:
				if node.rigidbody_enabled:
					print(node.rigidBody)

func _on_fridge_entered(body: Node2D) -> void:
	if body is GrabbableRigidBody or body is MovableObject:
		items_in_fridge.append(body)
	


func _on_fridge_exited(body: Node2D) -> void:
	if body is GrabbableRigidBody or body is MovableObject:
		items_in_fridge.erase(body)
