shader_type canvas_item;

uniform sampler2D texture1: filter_nearest;
uniform sampler2D texture2: filter_nearest;
uniform sampler2D texture3: filter_nearest;
uniform sampler2D texture4: filter_nearest;

uniform float factor: hint_range(0.0, 1.0) = 0.0;
uniform sampler2D dissolve_map: filter_nearest;
uniform vec4 liquid_color : source_color = vec4(1.0,1.0,1.0,1.0);
uniform float edge_softness : hint_range(0.0, 0.5) = 0.05;

bool isInBetween(float num, float _min, float _max) {
	return num >= _min && num < _max;
}

float remap(float value, float in_min, float in_max, float out_min, float out_max) {
    float t = (value - in_min) / (in_max - in_min);
    return mix(out_min, out_max, t);
}

void fragment() {
	//find fragment
	float third = 1.0/3.0;
	vec4 colorA, colorB;
	vec4 map = texture(dissolve_map, UV);
	float _mult = factor;

	if(isInBetween(factor, 0.0, 1. * third)) {
		colorA = texture(texture1, UV);
		colorB = texture(texture2, UV);
		_mult *= 3.;
	}
	
	else if(isInBetween(factor, 1. * third, 2. * third)) {
		colorA = texture(texture2, UV);
		colorB = texture(texture3, UV);
		_mult = remap(factor, third, 2. * third, 0.0, 1.0);
	}
	 else {
		colorA = texture(texture3, UV);
		colorB = texture(texture4,UV);
		_mult = remap(factor, 2. * third, 1.0, 0.0, 1.0);

	}
	
	
	float _factor = _mult - (map.r + 0.1 * (1. - factor));

	
	// adding 0.1 * (1. - factor) to compensate for pure black on dissolve map
	// not disappearing when factor is 0
	
	//inverse lerp
	//_factor = mix(0.0,3.0,_factor);
	//_factor -= floor(_factor);
	float blend = smoothstep(-edge_softness, edge_softness, _factor);

	COLOR = mix(colorA, colorB, blend);
	
	float brightness = dot(COLOR.rgb, vec3(0.299, 0.587, 0.114));

	// 0.214 is the brightness of the original brown
	float shade = brightness / 0.214;
	COLOR = vec4(liquid_color.rgb * shade, COLOR.a);
}