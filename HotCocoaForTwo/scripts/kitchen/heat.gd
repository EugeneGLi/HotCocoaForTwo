extends MovableObject

var _temperature = 0;
var flame_on := false
signal temp_change(new_temp: float)
@export var maxlimit : float = 1.75 * PI
@export var fire: TextureRect
var fire_mat: ShaderMaterial 
func _ready() -> void:
	if(fire != null):
		fire_mat = fire.material
		fire_mat.set_shader_parameter("fire_radius",0.0)
# Called when the node enters the scene tree for the first time.
@warning_ignore("unused_parameter")
func _on_main_thingy_grab_item(info: bool, hand: Area2D) -> void:
	isGrabbed = info
	_set_outline(info)
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
var stopped_moving = false
@warning_ignore("unused_parameter")
func _physics_process(delta: float) -> void:
	handle_grabbed(delta)
func change_fire(on_off : bool) :
	if(fire == null):
		return
	var fire_radius =  remap(_temperature, 0, 100,-0.0,0.45)
	if(on_off):
		fire_radius = 0.0
		flame_on = false
	if fire_radius > 0.1 and not flame_on:
		flame_on = true
		Sfx.play("stove_alight", 10.0, true, fire)
	fire_mat.set_shader_parameter("fire_radius", fire_radius)

func handle_grabbed(_delta: float) -> void:
	if !isGrabbed: return
	_temperature = roundf(remap(rotation, 0, maxlimit, 0, 100));
	temp_change.emit(_temperature)
	var angle = (position.angle_to(get_local_mouse_position()))
	if(_temperature >= 100  || is_equal_approx(_temperature, 100)):
		rotation = maxlimit
		_temperature = 100
		if(angle > 0):
			return
	elif(_temperature <= 0 || is_equal_approx(_temperature, 0)):
		rotation = 0
		_temperature = 0
		if(angle < 0):
			return
	angle = roundf(angle * 10) / 10

	if(not is_equal_approx(0,angle)):
		rotate(angle)
		if fmod(rotation,(PI) / 8) <= 0.05:
			Sfx.play("stove_click", 0.0, true, self)
		temp_change.emit(_temperature)
		change_fire(is_zero_approx(roundf(rotation)))

func _on_stove_entered(body: Node2D) -> void:
	if body is Pot:
		temp_change.connect(body._on_temp_changed)
		temp_change.emit(_temperature)

func _on_stove_exited(body: Node2D) -> void:
	if body is Pot:
		temp_change.disconnect(body._on_temp_changed)
