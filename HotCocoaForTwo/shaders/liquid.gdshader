shader_type canvas_item;

uniform vec2 water_line = vec2(0.0,1.0);
uniform float percent_filled : hint_range(0,1.0,0.1);

void fragment() {
	// UV is a vector
	if(percent_filled != 0.0) {
	float actual_percent_filled = (percent_filled * -2.0) + 1.0;
	vec2 uv = UV * 2.0 - 1.0;
	float dot_product = dot(water_line,uv);
	float fill_amount = step(actual_percent_filled, dot_product);
	COLOR = vec4(0.0,0.0,1.0, fill_amount);
	} else {
		COLOR = vec4(0.0,0.0,percent_filled,0.0);
	}
}