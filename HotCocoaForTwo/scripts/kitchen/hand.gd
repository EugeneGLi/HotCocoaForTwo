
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
static var instance : Hand = null
var grabbedItem: Area2D = null

##called when the hand interacts with a grabbable item
signal grab_item(info: bool, hand: Area2D)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if instance == null:
		instance = self
	else:
		push_error("multiple hands in scene")
	#assert(instance_count == 1, "Multiple Hand Objects exist!")


##Runs when the hand leaves the game to fix a bug of multiple hands
func _exit_tree() -> void:
	instance_count -= 1 # so the next game starts counting from zero

@warning_ignore("unused_parameter")
func _physics_process(delta: float) -> void:
	if hand:
		var new_position = get_local_mouse_position()
		hand.position = new_position
		if grabbedItem:
			var movable_object =  GlobalItemsDirectory.from_area(grabbedItem)
			if(movable_object.rigidbody_enabled):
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
			if area.is_in_group("Grabbable") and area.priority > current_priority:
				var movable_object = GlobalItemsDirectory.from_area(area)
				if movable_object == null or (movable_object.rigidbody_enabled and movable_object.rigidBody.freeze):
					continue
				toGrab = area
				current_priority = area.priority
				continue
		if toGrab != null:
				grabbedItem = toGrab
				GlobalItemsDirectory.from_area(grabbedItem)._on_main_thingy_grab_item(true, toGrab)
				grab_item.emit(true, toGrab)
				Sfx.play("click")

	if Input.is_action_just_released("Grab"):
		hand.texture = handSprites["OpenHand"]
		hand.rotation = 0
		if(grabbedItem != null):
			GlobalItemsDirectory.from_area(grabbedItem)._on_main_thingy_grab_item(false, grabbedItem)
			grab_item.emit(false, grabbedItem)
			var item_in_contact := false
			for area: Area2D in handHitBox.get_overlapping_areas():
				if(area.is_in_group("Grabbable") and area == grabbedItem):
					item_in_contact = true
			if(!item_in_contact):
				set_outline(false, grabbedItem)
			grabbedItem = null



func set_outline(state: bool, area: Area2D) -> void:
	if area.is_in_group("Grabbable"):
		var script = GlobalItemsDirectory.from_area(area)
		if(script == null || !script.has_method("_set_outline")):
			return
		script._set_outline(state)
func _on_hand_area_entered(area: Area2D) -> void:
	set_outline(true, area)


func _on_hand_area_exited(area: Area2D) -> void:
	set_outline(false, area)
