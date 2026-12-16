##Pot, used to put stuff in, to make hot chocolate
class_name Pot
extends MovableObject

##Used for sounds effects, recipe checkers, etc.
signal ingredient_added(type: Ingredient.Type, total: int)
signal contents_changed(total: int)
##Used when the pot reaches its max size
signal pot_full

##The most ingredients the pot will accept
@export_group("Constants")
@export var max_ingredients: int = 3
@export var max_capacity_in_mL: float = 20.0
@export_range(0.5, 2.0, 0.1) var animation_speed : float = 0.6
@export var heat_rate := 20.0
var portion_filled: float = 0.0
##the temperature of the pot, in celcius, handling
##melting for the pot. Boils at 100.0C
var current_temp: float = 0.0:
	set(value):
		current_temp = value
		for val: float in items_in_pot.keys():
			if value >= val && !is_full():
				var point = items_in_pot.get(val)
				if(point != null):
					if !point.is_empty():
						melt_items(point)
		if not is_boiling and 90 <= current_temp and not content_types.is_empty():
			is_boiling = true
			print("boiling sound")
		update_simmer()
##if the pot is boiling. Used to trigger the boiling sound effect
var is_boiling := false
##if the pot is on the stove
var on_stove := false
##The pot starts simmering once it has this temperature
@export var simmer_temp: float = 50.0
##How loud the simmer sound is
@export var simmer_volume_db: float = 6.0
var simmer_player := AudioStreamPlayer.new() # plays the bubbling loop
@export_group("Pot 2D")
##The grabbable template we'll add to the pot once its full
##Liquid pictures: slot 0 = Cocoa1, slot 1 = Cocoa2, slot 2 = Cocoa3
@export var pot_sprites : Array[Sprite2D] = []
##steam sprite. Only important for the steam material it holds
@export var steam_sprite : Sprite2D
##the steam material. Reacts to the pot's temperature and current ingredient amount
var steam_mat : ShaderMaterial
##when the pot is emptied, it returns to its original mass.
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

##ingredients dont just... melt the moment they're put in a pot!
##so, when put in a pot, the ingredient is put in a dictionary,
##where their melting points is the key, and it returns list of 
##the ingredients with the same melting point.
##once the temperature is reached in the pot, then
##the ingredients will melt.
var items_in_pot : Dictionary[float, Array]

##Runs once, when the pot first appears in the game
func _ready() -> void:
	super._ready()
	original_mass = self.mass
	# Set up the simmer sound
	simmer_player.stream = Sfx.SOUNDS["simmer"]
	simmer_player.volume_db = simmer_volume_db
	add_child(simmer_player)
	simmer_player.finished.connect(func(): if is_simmering(): simmer_player.play())
	if steam_sprite != null:
		steam_mat = steam_sprite.material
		steam_mat.set_shader_parameter("factor", 0.0)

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
	update_simmer()
	Sfx.play("pop",0.0,true,self)
	updated_look()
	ingredient_added.emit(ingredient.type, content_types.size())
	contents_changed.emit(content_types.size())
	self.mass += ingredient.mass
	portion_filled += ingredient.mass
	print("Pot now contains: ", get_contents_as_text())
	if is_full():
		print("this pot is full now!")
		rigidBody.angular_damp = 31
		pot_full.emit()
		bump_leftovers.call_deferred() # bump out anything still waiting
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

##True when the pot has something in it and has hot steam
func is_simmering() -> bool:
	return not content_types.is_empty() and current_temp >= simmer_temp

##Starts or stops the simmering bubble sound
func update_simmer() -> void:
	if is_simmering():
		if not simmer_player.playing:
			simmer_player.play()
	elif simmer_player.playing:
			simmer_player.stop()

##Used to empty the pot and its content_types
func empty_pot() -> void:
	content_types.clear()
	contents_changed.emit(content_types.size())
	self.mass = original_mass
	updated_look()
	update_simmer()

##RECIPES:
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
	elif milk >= 3:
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
		self.gravity_scale = 0
	else:
		self.gravity_scale = current_grav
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
			# Queues ingredients the player is holding or that are already used
			if ingredient.isGrabbed and not ingredient.ingredient_released.is_connected(_queue_item_to_be_put_in_pot):
				ingredient.ingredient_released.connect(_queue_item_to_be_put_in_pot)
				return
			##Check if the player is holding chopped chocolate
			if ingredient.type == Ingredient.Type.CHOCOLATE:
				var chocolate := ingredient as chocolate_bar
				if chocolate == null:
					return
				if not chocolate.is_chopped:
					return
			##liquids don't need to be melted, they already are!
			if(ingredient is Liquid):
				add_ingredient(ingredient)
				ingredient.use_up()
				return
			##adds ingredient to dictionary to melted later
			if(items_in_pot.get(ingredient.melting_point) == null):
				items_in_pot.set(ingredient.melting_point, [ingredient])
			else:
				(items_in_pot.get(ingredient.melting_point) as Array).append(ingredient)
			# If the pot is already hot enough, melt it right away
			current_temp = current_temp
			_on_temp_changed(current_temp)
	else:
		# The pot is full, so the ingredient goes back to its starting spot
		var extra: Ingredient = find_ingredient(area)
		if extra == null or extra.is_used:
			return
		if extra.isGrabbed:
			if not extra.ingredient_released.is_connected(_queue_item_to_be_put_in_pot):
				extra.ingredient_released.connect(_queue_item_to_be_put_in_pot)
		else:
			bump_out(extra)

##Knocks an ingredient out of the pot
func bump_out(ingredient: Ingredient) -> void:
	if ingredient.is_used or ingredient.isGrabbed:
		return
	var body := ingredient.rigidBody
	var side := signf(ingredient.global_position.x - global_position.x) # calculate which side the item bumps to
	if side == 0.0:
		side = 1.0
	body.sleeping = false
	body.linear_velocity = Vector2(side * 450.0, -500.0)

##Bumps out every ingredient that was still waiting to melt when the pot filled up
func bump_leftovers() -> void:
	for waiting: Array in items_in_pot.values():
		for item: Ingredient in waiting.duplicate():
			bump_out(item)
	items_in_pot.clear()

func _on_drop_area_exited(body: Area2D) -> void:
	if body.is_in_group("Grabbable"):
		var ingredient := find_ingredient(body)
		if ingredient != null and items_in_pot.get(ingredient.melting_point) != null:
			var arr = items_in_pot.get(ingredient.melting_point) as Array
			arr.erase(ingredient)
		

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
	var dissolve_start := mat.get_shader_parameter("factor") as float
	var distance : float = abs(initial_liquid_position_y + max_capacity_in_mL)
	# Stop the old animation
	if current_tween and current_tween.is_valid() and current_tween.is_running():
		current_tween.kill()
	var tween := liquid.create_tween()
	current_tween = tween
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.set_ease(Tween.EASE_OUT)
	tween.set_parallel(true)
	# Calculate where the liquid should be
	var target_y := initial_liquid_position_y - (distance / 3.0) * content_types.size()
	tween.tween_property(liquid, "position:y", target_y, animation_speed).set_delay(0.1)
	
	tween.tween_method(
		func(c: Color): mat.set_shader_parameter("liquid_color", c),
		color_start, new_color, animation_speed
	)
	tween.tween_method(
		func(c: Color): steam_mat.set_shader_parameter("glow_color", c),
		steam_mat.get_shader_parameter("glow_color"), new_color, animation_speed
	)
	tween.tween_method(
		func(f: float): mat.set_shader_parameter("factor", f),
		dissolve_start, new_dissolve, animation_speed
	).set_trans(Tween.TRANS_SINE)
	if not(temp_tween and temp_tween.is_valid() and temp_tween.is_running()):
		tween.tween_method(
			func(f: float):
				steam_mat.set_shader_parameter("factor", f),
				steam_mat.get_shader_parameter("factor"),
				inverse_lerp(0.0, 100.0, current_temp),
				current_temp / heat_rate + 8.0
				).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tween.finished

func handle_grabbed(_delta: float) -> void:
	if isGrabbed:
		var destination := get_global_mouse_position()
		var current := rigidBody.global_position
		var mass_offset : float = 1.0 if !self.is_full() else (self.mass)
		var distance: Vector2 = (current.lerp(destination, _delta * 1 / mass_offset))
		distance = distance - global_position
		self.linear_velocity = (distance / _delta).limit_length(max_speed)
		rigidBody.angular_velocity = move_toward(rigidBody.angular_velocity, 0.0, angular_damping * _delta * 10.0)


func melt_items(ingredients_to_melt: Array):
	var key : float
	for item: Ingredient in ingredients_to_melt:
		key = item.melting_point
		if add_ingredient(item):
			item.use_up()
		else:
			bump_out(item) # the pot filled up so bump out ingredient
	items_in_pot.erase(key)


func _on_stove_enter(body: Node2D) -> void:
	if body is Pot:
		body.on_stove = true


func _on_stove_exited(body: Node2D) -> void:
	if body is Pot:
		body.on_stove = false
		_on_temp_changed(0.0)

var temp_tween : Tween
func _on_temp_changed(new_temp: float) -> void:
	var duration := absf(new_temp - current_temp) / heat_rate
	if duration <= 0.0:
		return
	if temp_tween and temp_tween.is_valid() and temp_tween.is_running():
		temp_tween.kill()
	var tween = self.create_tween()
	temp_tween = tween
	tween.set_parallel(true)

	
	if(new_temp < current_temp):
		duration += 5.0
	tween.tween_property(self,"current_temp",new_temp, duration).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_LINEAR)
	if not content_types.is_empty():
		tween.tween_method(
			func(f: float):
				steam_mat.set_shader_parameter("factor", f),
				steam_mat.get_shader_parameter("factor"),
				inverse_lerp(0.0, 100.0, new_temp),
				duration + 8.0
			).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


var reset_requested := false
func _integrate_forces(state: PhysicsDirectBodyState2D) -> void:
	if reset_requested:
		print("reset")
		reset_requested = false
		state.transform = Transform2D(0.0,original_pos)
		state.linear_velocity = Vector2()
		state.angular_velocity = 0.0

func reset_position() -> void:
	reset_requested = true
