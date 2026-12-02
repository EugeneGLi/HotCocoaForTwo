shader_type canvas_item;

varying vec2 water_line;// = vec2(0.0,1.0);
uniform float percent_filled : hint_range(0,1.0,0.1);
uniform vec3 color : source_color;
void vertex() {
	mat2 inv = (mat2(MODEL_MATRIX[0].yx, MODEL_MATRIX[1].yx));
	water_line = normalize(inv * vec2(1.0, 0.0));
		
	
}

void fragment() {
	// UV is a vector
	vec2 uv = UV * 2.0 - 1.0;
	float actual_percent_filled = (percent_filled * -2.0) + 1.0;
	actual_percent_filled = (actual_percent_filled);
	float dot_product = dot(water_line,uv); // 
	float fill_amount = step(actual_percent_filled, (dot_product) + (sin(UV.x*3.14) * 2.0 - 1.0) * (0.05));
	COLOR = vec4(color, fill_amount);
}