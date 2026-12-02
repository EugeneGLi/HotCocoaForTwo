extends Node2D

@export var amplitude: float = 20.0   # how far it moves (pixels)
@export var frequency: float = 1.0    # full cycles per second
@export var yippee := true

var time: float = 0.0
var start_y: float

func _ready() -> void:
	start_y = position.y
	if !yippee:
		for child in get_children():
			var liquid = child.get_child(1);
			liquid.amplitude = amplitude
			liquid.frequency = frequency
			

func _process(delta: float) -> void:
	if !yippee: return
	position.y = start_y + (amplitude - (%VSlider.value * amplitude))
	var mat = material as ShaderMaterial
	mat.set_shader_parameter("factor", 1 - %VSlider.value) 
