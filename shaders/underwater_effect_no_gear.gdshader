
shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;
uniform sampler2D noise_texture : repeat_enable, filter_linear;

uniform vec4 tint : source_color = vec4(0.85, 0.95, 1.0, 1.0);

uniform float distortion_strength : hint_range(0.0, 0.1) = 0.015;
uniform float wave_speed : hint_range(0.0, 5.0) = 0.4;
uniform float noise_scale : hint_range(0.1, 20.0) = 3.0;
uniform float detail_strength : hint_range(0.0, 1.0) = 0.35;

void fragment() {
	vec2 uv = SCREEN_UV;
	float time = TIME * wave_speed;

	vec2 noise_uv_1 = UV * noise_scale + vec2(time * 0.13, time * 0.08);
	vec2 noise_uv_2 = UV * noise_scale * 1.83 + vec2(-time * 0.09, time * 0.16);

	vec2 noise_1 = texture(noise_texture, noise_uv_1).rg * 2.0 - 1.0;
	vec2 noise_2 = texture(noise_texture, noise_uv_2).rg * 2.0 - 1.0;

	vec2 distortion = noise_1 + noise_2 * detail_strength;

	vec2 distorted_uv = clamp(
		uv + distortion * distortion_strength,
		vec2(0.001),
		vec2(0.999)
	);

	vec4 screen_color = texture(screen_texture, distorted_uv);

	COLOR = vec4(screen_color.rgb * tint.rgb, screen_color.a);
}
