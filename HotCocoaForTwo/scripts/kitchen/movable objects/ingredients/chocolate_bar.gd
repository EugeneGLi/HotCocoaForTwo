class_name chocolate_bar
extends Ingredient

signal chop_progress_changed(progress: float)

const REQUIRED_CHOPS := 2

var chop_count: int = 0
@export var is_chopped: bool = false
@onready var chop_circle: ChopCircle = $GrabbableTemplate/ChopCircle
@onready var bar_sprite: Sprite2D = $GrabbableTemplate/Sprite
##The picture shown once the chocolate is chopped (the one with no wrapper)
@export var chopped_texture: Texture2D
var wrapped_texture: Texture2D # the starting picture
##How big the chopped picture is (the wrapped picture uses the Sprite's own scale)
@export var chopped_scale: Vector2 = Vector2(2, 2)
var wrapped_scale: Vector2 # the starting size
@export var chopped_rotation_degrees: float = 0.0
@export var chopped_offset: Vector2 = Vector2.ZERO
var wrapped_rotation: float # the starting tilt and shift
var wrapped_offset: Vector2

##Chocolate is chopped, allowing it to be placed in pot
func chop() -> bool:
	if is_chopped:
		return false
	chop_count += 1
	is_chopped = chop_count >= REQUIRED_CHOPS
	chop_progress_changed.emit(float(chop_count) / REQUIRED_CHOPS)
	Sfx.play("chop", 0.0, true) # the last chop is the big crunch
	if is_chopped and chopped_texture != null:
		bar_sprite.texture = chopped_texture
		bar_sprite.scale = chopped_scale
		bar_sprite.rotation_degrees = chopped_rotation_degrees
		bar_sprite.offset = chopped_offset
	return true

func _ready() -> void:
	super._ready()
	wrapped_texture = bar_sprite.texture
	wrapped_scale = bar_sprite.scale
	wrapped_rotation = bar_sprite.rotation_degrees
	wrapped_offset = bar_sprite.offset
	chop_progress_changed.connect(chop_circle.set_progress)

func respawn() -> void:
	super.respawn() # restart
	chop_count = 0
	is_chopped = false
	chop_circle.set_progress(0.0)
	bar_sprite.texture = wrapped_texture # put the wrapper back on
	bar_sprite.scale = wrapped_scale
	bar_sprite.rotation_degrees = wrapped_rotation
	bar_sprite.offset = wrapped_offset
