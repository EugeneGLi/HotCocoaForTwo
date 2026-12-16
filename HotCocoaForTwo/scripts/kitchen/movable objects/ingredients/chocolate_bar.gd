class_name chocolate_bar
extends Ingredient

const REQUIRED_CHOPS := 2

var chop_count: int = 0
@export var is_chopped: bool = false
@onready var bar_sprite: Sprite2D = $GrabbableTemplate/Sprite
##The unwrapped chocolate picture shown after the first cut
@export var chopped_texture: Texture2D
var wrapped_texture: Texture2D # the starting picture
##How big the unwrapped picture is (the wrapped picture uses the Sprite's own scale)
@export var chopped_scale: Vector2 = Vector2(2, 2)
var wrapped_scale: Vector2 # the starting size
@export var chopped_rotation_degrees: float = 0.0
@export var chopped_offset: Vector2 = Vector2.ZERO
var wrapped_rotation: float # the starting tilt and shift
var wrapped_offset: Vector2
var cut_marks: Array[Line2D] = []

##Chocolate is chopped, allowing it to be placed in pot
func chop() -> bool:
	if is_chopped:
		return false
	chop_count += 1
	is_chopped = chop_count >= REQUIRED_CHOPS
	Sfx.play("chop", 0.0, true) # the last chop is the big crunch
	_update_chop_visual()
	return true

func _ready() -> void:
	super._ready()
	wrapped_texture = bar_sprite.texture
	wrapped_scale = bar_sprite.scale
	wrapped_rotation = bar_sprite.rotation_degrees
	wrapped_offset = bar_sprite.offset
	if is_chopped:
		chop_count = REQUIRED_CHOPS
		_update_chop_visual()

func _update_chop_visual() -> void:
	if chopped_texture != null:
		bar_sprite.texture = chopped_texture
		bar_sprite.scale = chopped_scale
		bar_sprite.rotation_degrees = chopped_rotation_degrees
		bar_sprite.offset = chopped_offset

	_clear_cut_marks()
	var visual_texture := bar_sprite.texture
	if chop_count <= 0 or visual_texture == null:
		return

	var visible_rect := visual_texture.get_image().get_used_rect()
	if visible_rect.size == Vector2i.ZERO:
		return

	var texture_size := Vector2(visual_texture.get_size())
	var bounds_position := Vector2(visible_rect.position) - texture_size / 2.0
	var bounds_size := Vector2(visible_rect.size)
	var center_y := bounds_position.y + bounds_size.y / 2.0
	var cut_positions: Array[float] = [center_y]
	if chop_count >= REQUIRED_CHOPS:
		var quarter_height := bounds_size.y / 4.0
		cut_positions = [
			center_y - quarter_height,
			center_y,
			center_y + quarter_height
		]

	for cut_y: float in cut_positions:
		var cut_mark := Line2D.new()
		cut_mark.position = bar_sprite.offset
		cut_mark.width = maxf(10.0, bounds_size.x * 0.035)
		cut_mark.default_color = Color(0.12, 0.06, 0.03, 0.95)
		cut_mark.points = PackedVector2Array([
			Vector2(bounds_position.x, cut_y),
			Vector2(bounds_position.x + bounds_size.x, cut_y)
		])
		bar_sprite.add_child(cut_mark)
		cut_marks.append(cut_mark)

func _clear_cut_marks() -> void:
	for mark: Line2D in cut_marks:
		bar_sprite.remove_child(mark)
		mark.queue_free()
	cut_marks.clear()

func respawn() -> void:
	super.respawn() # restart
	chop_count = 0
	is_chopped = false
	_clear_cut_marks()
	bar_sprite.texture = wrapped_texture # put the wrapper back on
	bar_sprite.scale = wrapped_scale
	bar_sprite.rotation_degrees = wrapped_rotation
	bar_sprite.offset = wrapped_offset
