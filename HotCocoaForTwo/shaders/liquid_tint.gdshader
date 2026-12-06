shader_type canvas_item;

// pot.gd sets "liquid_color" whenever an ingredient is added
uniform vec4 liquid_color : source_color = vec4(1.0,1.0,1.0,1.0);

void fragment() {
	vec4 art = texture(TEXTURE, UV);
	float brightness = dot(art.rgb, vec3(0.299, 0.587, 0.114));

	// 0.214 is the brightness of the original brown
	float shade = brightness / 0.214;

	COLOR = vec4(liquid_color.rgb * shade, art.a);
}