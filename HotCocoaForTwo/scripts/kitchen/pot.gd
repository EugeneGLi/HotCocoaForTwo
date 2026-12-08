##Pot, used to put stuff in, to make hot chocolate
class_name Pot
extends MovableObject

##Used for sounds effects, recipe checkers, etc.
signal ingredient_added(type: Ingredient.Type, total: int)
##Used when the pot reaches its max size
signal pot_full

##The most ingredients the pot will accept
@export_group("Constants")
@export var max_ingredients: int = 3
@export var max_capacity_in_mL: float = 20.0
@export_range(0.5, 2.0, 0.1) var animation_speed : float = 0.6
var portion_filled: float = 0.0
##the temperature of the pot, in celcius, handling
##melting for the pot. Boils at 100.0C
var current_temp: float = 0.0

@export_group("Pot 2D")
##The grabbable template we'll add to the pot once its full
##Liquid pictures: slot 0 = Cocoa1, slot 1 = Cocoa2, slot 2 = Cocoa3
@export var pot_sprites : Array[Sprite2D] = []

var original_gravity : float
var original_mass: float
##Which color each ingredient gives the pot
const INGREDIENT_COLORS: Dictionary[Ingredient.Type, Color] = {
	Ingredient.Type.CHOCOLATE: Color(0.45, 0.25, 0.10),
	Ingredient.Type.MILK: Color(1.0, 0.97, 0.85),
	Ingredient.Type.MARSHMALLOW: Color(1.0, 0.65, 0.80)
}
@onready var liquid: Sprite2D = $Liquid
@onready var initial_liquid_position_y: float = liquid.position.y 
@onready var drop_area: Area2D = $DropArea

##Every ingredient that has been added to the pot is stored here
var content_types: Array[Ingredient.Type] = []

##Runs once, when the pot first appears in the game
func _ready() -> void:
	original_gravity = self.gravity_scale
	original_mass = self.mass
	#update_look()

func _physics_process(_delta: float) -> void:
	# Follow the mouse while the player holds the pot
	handle_grabbed(_delta)

##Find the node that has the Ingredient script on it. Returns null if there isn't one
func find_ingredient(area: Area2D) -> Ingredient:
	var node: Node = area.get_parent()
	while node != null:
		if node is Ingredient:
			return node as Ingredient
		node = node.get_parent()
	return null

##Try to put an ingredient in the pot
func add_ingredient(ingredient: Ingredient) -> bool:
	if is_full():
		return false
	content_types.append(ingredient.type)
	updated_look()
	ingredient_added.emit(ingredient.type, content_types.size())
	self.mass += ingredient.mass
	portion_filled += ingredient.mass
	
	print("Pot now contains: ", get_contents_as_text())
	if is_full():
		#%grabbable_collision.set_deferred("disabled", false)
		print("this pot is full now!")
		pot_full.emit()
	return true

##Used to check if the pot is full
func is_full() -> bool:
	return content_types.size() >= max_ingredients

##Used to check how many of one kind of ingredient there is in the pot
func count_of(type: Ingredient.Type) -> int:
	return content_types.count(type)

##Used to check if the pot has this certain ingredient
func has_ingredient(type: Ingredient.Type) -> bool:
	return content_types.has(type)

##Used to get a copy of the list of everything in the pot
func get_contents() -> Array[Ingredient.Type]:
	return content_types.duplicate()

##Used to get the content_types as readable text, like "CHOCOLATE, MILK"
func get_contents_as_text() -> String:
	var names: Array[String] = []
	for type in content_types:
		names.append(Ingredient.Type.keys()[type])
	return ", ".join(names)

##Used to empty the pot and its content_types
func empty_pot() -> void:
	content_types.clear()
	self.mass = original_mass
	liquid.position.y = initial_liquid_position_y
	updated_look()
	
##RECIPES
##The first line that is true takes priority, so put the most specific drinks at the
##top and the basic ones lower down
func get_drink() -> String:
	# Store the amount of each ingredient for easy access
	var chocolate := count_of(Ingredient.Type.CHOCOLATE)
	var milk := count_of(Ingredient.Type.MILK)
	var marshmallow := count_of(Ingredient.Type.MARSHMALLOW)

	if chocolate >= 1 and milk >= 1 and marshmallow >= 1:
		return "Traditional Hot Chocolate"
	elif marshmallow >= 3:
		return "Marshmallow Soup"
	elif chocolate >= 2:
		return "Chocolate Chocolate"
	elif milk >= 2:
		return "Hot Milk"
	elif chocolate >= 1 and milk >= 1:
		return "Hot Chocolate"
	else:
		return "Mystery Brew"

##The color of the liquid inside the pot
func get_liquid_color() -> Color:
	if content_types.is_empty():
		return Color.WHITE
	var total := INGREDIENT_COLORS.get(content_types[-1], Color.GRAY)  as Color
	# gray if no color is set
	return total

##Updates the pot's appearance to match what is inside of it
func updated_look() -> void:
	liquid.visible = true
	# Only the liquid gets the color update, the rest of the pot doesn't
	var current_liquid_color := liquid.material.get_shader_parameter("liquid_color") as Color
	var incoming_liquid_color := get_liquid_color()
	var resulting_color : Color
	if content_types.size() <= 1:
		resulting_color = incoming_liquid_color
	else:
		resulting_color = current_liquid_color.lerp(incoming_liquid_color, 0.5)
	var updated_transition :=  inverse_lerp(0.0, max_ingredients, content_types.size())
	tween_liquid(resulting_color, updated_transition)
## this function handles grabbin!
func _on_main_thingy_grab_item(info: bool, node: Area2D) -> void:
	if node != %WhenGrabbable:
		return
	if(info):
		self.freeze = false
		self.gravity_scale = 0
	else:
		self.gravity_scale = original_gravity
	isGrabbed = info

func _set_outline(state: bool):
	if(pot_sprites.is_empty()):
		return
	for _sprite : Sprite2D in pot_sprites:
		if(_sprite.material == null):
			continue;
		var mat: ShaderMaterial = _sprite.material as ShaderMaterial
		mat.set_shader_parameter("active", state)


func _on_drop_area_entered(area: Area2D) -> void:
	# Catch ingredients that fall into the pot
	if not is_full():
		#for area in drop_area.get_overlapping_areas():
			var ingredient: Ingredient = find_ingredient(area)
			if ingredient == null or ingredient.is_used:
				return
			# Skip ingredients the player is holding or that are already used
			if ingredient.isGrabbed:
				ingredient.ingredient_released.connect(_queue_item_to_be_put_in_pot)
				return
			##Check if the player is holding chopped chocolate
			if ingredient.type == Ingredient.Type.CHOCOLATE:
				var chocolate := ingredient as chocolate_bar
				if chocolate == null:
					return
				if not chocolate.is_chopped:
					return
			if add_ingredient(ingredient):
				ingredient.use_up() # the ingredient disappears

func _queue_item_to_be_put_in_pot(area:Area2D, ingredient: Ingredient):
	var index = drop_area.get_overlapping_areas().find(area)
	if index >= 0:
		_on_drop_area_entered(area)
	else:
		ingredient.ingredient_released.disconnect(_queue_item_to_be_put_in_pot)

var current_tween: Tween
func tween_liquid(new_color: Color, new_dissolve: float) -> void:
	var mat := liquid.material as ShaderMaterial
	var color_start := mat.get_shader_parameter("liquid_color") as Color
	var dissolve_start = mat.get_shader_parameter("factor")
	var distance = abs(initial_liquid_position_y + max_capacity_in_mL)
	

	if current_tween and current_tween.is_valid():
		current_tween.kill()
	var tween := liquid.create_tween()
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.set_ease(Tween.EASE_OUT)
	tween.set_parallel(true)

	tween.tween_property(liquid, "position:y",  \
	liquid.position.y - (distance / 3), animation_speed).set_delay(0.1)
	
	tween.tween_method(
		func(c: Color): mat.set_shader_parameter("liquid_color", c),
		color_start, new_color, animation_speed
	)
	tween.tween_method(
		func(f: float): mat.set_shader_parameter("factor", f),
		dissolve_start, new_dissolve, animation_speed
	).set_trans(Tween.TRANS_SINE)
	await tween.finished


func handle_grabbed(_delta: float) -> void:
	if isGrabbed:
		var destination := get_global_mouse_position()
		var current := global_position
		var mass_offset = 1.0 if !self.is_full() else (self.mass)
		var distance: Vector2 = to_local(current.lerp(destination, _delta * 1 / mass_offset))
		self.linear_velocity = (distance / _delta).limit_length(max_speed)
		self.angular_velocity = 0
