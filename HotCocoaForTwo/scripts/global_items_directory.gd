class_name ItemsDict
extends Node
##I need to keep track of all of the movable objects
##as well as their corresponding rigidbodies, areas
##need dictionaries that I can use to reference any 
##Movable Object from their Area2D or their RigidBody2D


##dictionary that holds the key pair value for
##grabbable items such that [grabbled item's area , grabbable item node]
var Areas : Dictionary[Area2D, MovableObject]
##dictionary that holds the key pair value for
##grabbable items such that [grabbled item's main rigidbody , grabbable item node]
var RigidBodies : Dictionary[RigidBody2D, MovableObject]
signal setup_done()

var Hand_node: Hand = null
func _ready() -> void:
	setup()
	await setup_done
##sets up the databases
func setup():
	for node in get_tree().get_nodes_in_group("InteractableObject"):
		if node is not MovableObject:
			push_error("Non-MovableObject %s is classified as Interactable")
			continue
		node = node as MovableObject
		Areas.set(node.area2d, node)
		if node.rigidbody_enabled:
			RigidBodies.set(node.rigidBody, node)
	setup_done.emit()
func refresh() -> void:
	setup()
	await(setup_done)

func from_area(area: Area2D) -> MovableObject:
	return Areas.get(area, null)

func from_rigid_body(rb: RigidBody2D) -> MovableObject:
	return RigidBodies.get(rb, null)

func set_area_pair_for(value: MovableObject) -> void:
	Areas.set(value.area2d, value)

func set_rb_pair_for(value: MovableObject) -> void:
	RigidBodies.set(value.rigidBody, value)

func set_hand(hand : Hand) -> void:
	Hand_node = hand
