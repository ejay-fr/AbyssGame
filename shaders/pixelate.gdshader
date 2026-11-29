shader_type canvas_item;

//--
uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;

//--
uniform float dithering : hint_range(2.0, 10.0, 2.0) = 8.0f;

const float dither[16] = float[16](
	-4.0, 0.0, -3.0, 1.0,
	2.0, -2.0, 3.0, -1.0,
	-3.0, 1.0, -4.0, 0.0,
	3.0, -1.0, 2.0, -2.0
);

//--
void fragment() {
	vec3 screen_color = texture(screen_texture, UV).rgb;
	
	//--
	int x = int(FRAGCOORD.x) % 4;
	int y = int(FRAGCOORD.y) % 4;
	int index = y * 4 + x;
	
	float dither_offset = (dither[index] / -dithering);
	
	//--
	vec3 quantize_color = floor((screen_color * 255.0) / 8.0f + dither_offset) / 31.0f;
	
	//--
	COLOR = vec4(quantize_color, 1.0);
}
