
##the main way of interaction.
## controled by the mouse.
class_name Hand
extends Node2D
##the sprite the follows the mouse
@export var hand:Sprite2D
##the hitbox of the hand. Anything Grabbable
##that interacts with this hit box will be grabbed
@export var handHitBox: Area2D
##data structure holding the various sprits of the hand
@export var handSprites: Dictionary[String, Texture2D] = {
	"OpenHand" : null,
	"ClosedHand": null
}
static var instance_count = 0
var grabbedItem: Area2D = null

##called when the hand interacts with a grabbable item
signal grab_item(info: bool, hand: Area2D)

##dictionary that holds the key pair value for
##grabbable items such that [grabbled item's area , grabbable item node]
var grabbable_dictionary : Dictionary[Area2D, MovableObject]
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	instance_count+=1
	assert(instance_count == 1, "Multiple Hand Objects exist!")
	setup_grabbables()

##Runs when the hand leaves the game to fix a bug of multiple hands
func _exit_tree() -> void:
	instance_count -= 1 # so the next game starts counting from zero

@warning_ignore("unused_parameter")
func _physics_process(delta: float) -> void:
	if hand:
		var new_position = get_local_mouse_position()
		hand.position = new_position
		if grabbedItem:
			var movable_object =  grabbable_dictionary.get(grabbedItem) as MovableObject
			if(movable_object.rigidBody != null):
				hand.rotation = movable_object.rigidBody.rotation
			else:
				hand.rotation = movable_object.rotation


@warning_ignore("unused_parameter")
func _input(event: InputEvent) -> void:
	if not hand:
		return
	if Input.is_action_pressed("Grab"):
		#check for collisions
		hand.texture = handSprites["ClosedHand"]
	if Input.is_action_just_pressed("Grab"):
		var current_priority : int = -1
		var toGrab : Area2D = null
		for area: Area2D in handHitBox.get_overlapping_areas():
			#if grabbable
			if area.is_in_group("BlocksInteraction") and area.priority > current_priority:
				current_priority = area.priority
				toGrab = null
				continue
			if area.is_in_group("Grabbable") and area.priority > current_priority:
				#grab
				toGrab = area
				continue
		if toGrab != null:
				grabbedItem = toGrab
				grabbable_dictionary.get(toGrab)._on_main_thingy_grab_item(true, toGrab)
				grab_item.emit(true, toGrab)
				Sfx.play("click")

	if Input.is_action_just_released("Grab"):
		hand.texture = handSprites["OpenHand"]
		hand.rotation = 0
		if(grabbedItem != null):
			grabbable_dictionary.get(grabbedItem)._on_main_thingy_grab_item(false, grabbedItem)
			grab_item.emit(false, grabbedItem)
			var item_in_contact := false
			for area: Area2D in handHitBox.get_overlapping_areas():
				if(area.is_in_group("Grabbable") and area == grabbedItem):
					item_in_contact = true
			if(!item_in_contact):
				set_outline(false, grabbedItem)
			grabbedItem = null

##connects all grabbable objects in the scene to
##the grab signal the hand emits when interacting with a grabbable area
##a grabbable object must have a _on_main_thingy_grab_item method, or nothing will happen
##ALSO ALSO, the node with that script should be the grandparent of the grabbable area
func setup_grabbables() -> void:
	for node in get_tree().get_nodes_in_group("Grabbable"):
		var parent = _find_grab_handler(node)
		if(parent == null):
			print(error_string(ERR_CANT_ACQUIRE_RESOURCE) + ": given node " + \
			 str(node) + " does not have the method \
			(_on_main_thingy_grab_item()) to handle grabbing")
			continue
		grabbable_dictionary.set(node,parent)
		#grab_item.connect(parent._on_main_thingy_grab_item)
		
func _find_grab_handler(start: Node) -> MovableObject:
	var current := start
	while current != null:
		if current.has_method("_on_main_thingy_grab_item"):
			return current
		current = current.get_parent()
	return null

func set_outline(state: bool, area: Area2D) -> void:
	if area.is_in_group("Grabbable"):
		var script = grabbable_dictionary.get(area, null)
		if(script == null || !script.has_method("_set_outline")):
			return
		script._set_outline(state)
func _on_hand_area_entered(area: Area2D) -> void:
	set_outline(true, area)


func _on_hand_area_exited(area: Area2D) -> void:
	if(grabbedItem == null):
		set_outline(false, area)
