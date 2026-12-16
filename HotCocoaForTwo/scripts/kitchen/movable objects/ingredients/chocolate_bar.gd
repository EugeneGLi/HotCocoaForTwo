class_name chocolate_bar
extends Ingredient

const REQUIRED_CHOPS := 2
const PIECE_GAP := 32.0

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
var chop_pieces: Array[Sprite2D] = []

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
	var visual_texture := chopped_texture if chopped_texture != null else wrapped_texture
	if chop_count <= 0 or visual_texture == null:
		return

	if chopped_texture != null:
		bar_sprite.texture = chopped_texture
		bar_sprite.scale = chopped_scale
		bar_sprite.rotation_degrees = chopped_rotation_degrees
		bar_sprite.offset = chopped_offset

	_clear_chop_pieces()
	var visible_rect := visual_texture.get_image().get_used_rect()
	if visible_rect.size == Vector2i.ZERO:
		return

	var texture_size := Vector2(visual_texture.get_size())
	var piece_count := chop_count + 1
	for piece_index in range(piece_count):
		var start_y := visible_rect.position.y + roundi(float(visible_rect.size.y) * piece_index / piece_count)
		var end_y := visible_rect.position.y + roundi(float(visible_rect.size.y) * (piece_index + 1) / piece_count)
		var region_rect := Rect2(
			Vector2(visible_rect.position.x, start_y),
			Vector2(visible_rect.size.x, end_y - start_y)
		)
		var piece := Sprite2D.new()
		piece.texture = visual_texture
		piece.region_enabled = true
		piece.region_rect = region_rect
		piece.texture_filter = bar_sprite.texture_filter
		piece.material = bar_sprite.material
		piece.position = region_rect.get_center() - texture_size / 2.0 + bar_sprite.offset
		piece.position.y += (float(piece_index) - float(piece_count - 1) / 2.0) * PIECE_GAP
		bar_sprite.add_child(piece)
		chop_pieces.append(piece)

	bar_sprite.texture = null

func _clear_chop_pieces() -> void:
	for piece: Sprite2D in chop_pieces:
		bar_sprite.remove_child(piece)
		piece.queue_free()
	chop_pieces.clear()

func respawn() -> void:
	super.respawn() # restart
	chop_count = 0
	is_chopped = false
	_clear_chop_pieces()
	bar_sprite.texture = wrapped_texture # put the wrapper back on
	bar_sprite.scale = wrapped_scale
	bar_sprite.rotation_degrees = wrapped_rotation
	bar_sprite.offset = wrapped_offset
