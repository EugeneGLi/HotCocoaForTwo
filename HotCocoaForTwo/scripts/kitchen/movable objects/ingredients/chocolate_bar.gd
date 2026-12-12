class_name chocolate_bar
extends Ingredient

signal chop_progress_changed(progress: float)

const REQUIRED_CHOPS := 2

var chop_count: int = 0
@export var is_chopped: bool = false
@onready var chop_circle: ChopCircle = $GrabbableTemplate/ChopCircle

##Chocolate is chopped, allowing it to be placed in pot
func chop() -> bool:
	if is_chopped:
		return false

	chop_count += 1
	is_chopped = chop_count >= REQUIRED_CHOPS
	chop_progress_changed.emit(float(chop_count) / REQUIRED_CHOPS)
	return true
	
func _ready() -> void:
	super._ready()  
	chop_progress_changed.connect(chop_circle.set_progress)

func respawn() -> void:
	super.respawn() # restart
	chop_count = 0
	is_chopped = false
	chop_circle.set_progress(0.0)
