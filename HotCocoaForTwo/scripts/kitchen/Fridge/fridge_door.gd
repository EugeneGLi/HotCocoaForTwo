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
@export var platforms : StaticBody2D
signal toggle_door(state: bool)
var is_open := false
func _ready() -> void:
	close_door_handle = sprite.texture
	left_limit = sprite.position.x
	position_x = sprite.position.x
	stored_ingredients = $StoredIngredients




var temp  = true



func _on_main_thingy_grab_item(info: bool, hand: Area2D) -> void:
	if area2d != hand:
		return
	isGrabbed = info

@warning_ignore("unused_parameter")
func _physics_process(delta: float) -> void:
	if temp and not fridge_area.get_overlapping_areas().is_empty():
		temp = !temp
		for area in fridge_area.get_overlapping_areas():
			var movable_object = GlobalItemsDirectory.from_area(area)
			if movable_object == null:
				continue
			if movable_object.rigidbody_enabled:
				items_in_fridge.append(movable_object.rigidBody)
				if movable_object is Ingredient:
					var body := movable_object.rigidBody as GrabbableRigidBody
					if body != null and not body.position_reset.is_connected(_on_fridge_item_reset.bind(body)):
						body.position_reset.connect(_on_fridge_item_reset.bind(body))
				_on_toggle_door(is_open)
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

var items_in_fridge : Array[RigidBody2D]= []
##temp array to reduce repetitive calls
func _on_toggle_door(state: bool) -> void:
	door_close.visible = !state
	door_open.visible = state
	if state: # open
		move_child(sprite,1)
		sprite.texture = open_door_handle
	else: # close
		move_child(sprite,4)
		sprite.texture = close_door_handle
	
	for item in items_in_fridge:
		if not GlobalItemsDirectory.RigidBodies.has(item):
			continue
		_set_item_door_state(item, state)
	for platform in platforms.get_children():
		platform.disabled = !state

func _set_item_door_state(item: RigidBody2D, state: bool) -> void:
	item.freeze = !state
	var movable_object = GlobalItemsDirectory.from_rigid_body(item)
	if movable_object == null:
		return
	if movable_object.sprite != null:
		movable_object.sprite.visible = state
	for child in item.get_children():
		if child is CollisionShape2D or child is CollisionPolygon2D:
			child.disabled = !state

func _on_fridge_item_reset(body: GrabbableRigidBody) -> void:
	_fridge_enter_helper(body)
	if not is_open:
		_set_item_door_state(body, false)


func _on_fridge_entered(body: Node2D) -> void:
	if !is_open or body is not RigidBody2D:
		return
	_fridge_enter_helper(body)
func _fridge_enter_helper(body: Node2D) -> void:
	if body is RigidBody2D and body not in items_in_fridge:
		items_in_fridge.append(body)
func _on_fridge_exited(body: Node2D) -> void:
	if body is not RigidBody2D:
		return
	if  not is_open:
		return
	items_in_fridge.erase(body)
