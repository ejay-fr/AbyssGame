
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled,
    diffuse_burley, specular_schlick_ggx;

//-- Colors
uniform vec4 deep_color : source_color = vec4(0.012, 0.075, 0.13, 1.0);
uniform vec4 shallow_color : source_color = vec4(0.04, 0.32, 0.38, 1.0);
uniform vec4 crest_color : source_color = vec4(0.25, 0.55, 0.60, 1.0);

//-- Waves
uniform float ocean_time = 0.0;
uniform float wave_height = 1.8;
uniform float wave_length = 28.0;
uniform float wave_speed = 1.0;
uniform float steepness = 0.35;

//-- Regions
const int MAX_REGIONS = 16;

uniform int region_count = 0;
uniform vec4 region_data[16];
uniform vec4 region_settings[16];

//-- Normal maps
uniform sampler2D normal_map_1 : hint_normal, repeat_enable;
uniform sampler2D normal_map_2 : hint_normal, repeat_enable;
uniform sampler2D distortion_map : hint_normal, repeat_enable;

uniform float normal_scale_1 = 0.08;
uniform float normal_scale_2 = 0.035;
uniform float normal_strength = 0.65;
uniform float normal_speed_1 = 0.025;
uniform float normal_speed_2 = 0.015;

uniform float distortion_scale = 0.008;
uniform float distortion_strength = 0.15;

//-- Refraction
uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;
uniform sampler2D depth_texture : hint_depth_texture, repeat_disable, filter_nearest;

uniform float refraction_strength : hint_range(0.0, 0.1) = 0.015;
uniform float absorption_strength : hint_range(0.01, 2.0) = 0.35;
uniform float shallow_alpha : hint_range(0.0, 1.0) = 0.12;

//-- Surface
uniform float roughness_value = 0.12;
uniform float fresnel_strength = 0.45;
uniform float crest_strength = 0.3;

//-- Varyings
varying vec3 world_pos;
varying float wave_elevation;
varying float surface_view_depth;
varying float region_strength;

//-- Regions
float get_region_strength(vec2 pos) {
    float strength = 1.0;

    for (int i = 0; i < MAX_REGIONS; i++) {
        if (i >= region_count) {
            break;
        }

        vec4 data = region_data[i];
        vec4 settings = region_settings[i];

        vec2 center = data.xy;
        vec2 half_size = data.zw * 0.5;

        float angle = settings.x;
        float region_wave_strength = settings.y;
        float blend_distance = settings.z;

        vec2 offset = pos - center;

        float c = cos(angle);
        float s = sin(angle);

        vec2 local_pos = vec2(
            c * offset.x + s * offset.y,
            -s * offset.x + c * offset.y
        );

        vec2 distance = abs(local_pos) - half_size;
        float edge = max(distance.x, distance.y);

        float blend = smoothstep(
            -max(blend_distance, 0.001),
            0.0,
            edge
        );

        float current_strength = mix(
            region_wave_strength,
            1.0,
            blend
        );

        strength = min(strength, current_strength);
    }

    return strength;
}

//-- Gerstner wave
vec3 gerstner_wave(
    vec2 pos,
    vec2 direction,
    float amplitude,
    float wavelength,
    float speed,
    float steep
) {
    direction = normalize(direction);

    float k = 6.283185 / wavelength;
    float phase = k * dot(direction, pos) - ocean_time * speed;

    return vec3(
        direction.x * steep * amplitude * cos(phase),
        amplitude * sin(phase),
        direction.y * steep * amplitude * cos(phase)
    );
}

//-- Vertex displacement
void vertex() {
    vec3 world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
    vec2 pos = world_position.xz;

    vec3 displacement = vec3(0.0);

    displacement += gerstner_wave(
        pos, vec2(1.0, 0.25),
        wave_height, wave_length,
        wave_speed, steepness
    );

    displacement += gerstner_wave(
        pos, vec2(-0.35, 1.0),
        wave_height * 0.55,
        wave_length * 0.65,
        wave_speed * 1.25,
        steepness * 0.6
    );

    displacement += gerstner_wave(
        pos, vec2(0.75, -0.45),
        wave_height * 0.25,
        wave_length * 0.4,
        wave_speed * 1.6,
        steepness * 0.3
    );

    region_strength = get_region_strength(pos);
    displacement *= region_strength;

    VERTEX += displacement;

    world_pos = world_position + displacement;
    wave_elevation = displacement.y;

    vec4 view_position = VIEW_MATRIX * vec4(world_pos, 1.0);
    surface_view_depth = -view_position.z;
}

//-- Linear depth
float get_linear_depth(vec2 uv, mat4 inverse_projection) {
    float depth = texture(depth_texture, uv).r;

    vec4 ndc = vec4(
        uv * 2.0 - 1.0,
        depth,
        1.0
    );

    vec4 view_pos = inverse_projection * ndc;

    return -view_pos.z / view_pos.w;
}

//-- Fragment
void fragment() {
    vec2 pos = world_pos.xz;

    vec2 distortion_uv = pos * distortion_scale
        + vec2(ocean_time * 0.008, ocean_time * 0.003);

    vec2 distortion = (
        texture(distortion_map, distortion_uv).rg * 2.0 - 1.0
    ) * distortion_strength;

    vec2 uv1 = (pos + distortion) * normal_scale_1
        + vec2(
            ocean_time * normal_speed_1,
            ocean_time * normal_speed_1 * 0.3
        );

    vec2 uv2 = (pos - distortion) * normal_scale_2
        + vec2(
            -ocean_time * normal_speed_2 * 0.6,
            ocean_time * normal_speed_2
        );

    vec3 n1 = texture(normal_map_1, uv1).rgb * 2.0 - 1.0;
    vec3 n2 = texture(normal_map_2, uv2).rgb * 2.0 - 1.0;

    vec2 ripple = (n1.xy + n2.xy)
        * normal_strength
        * region_strength;

    NORMAL_MAP = vec3(
        ripple * 0.5 + 0.5,
        1.0
    );

    NORMAL_MAP_DEPTH = 1.0;

    float scene_depth = get_linear_depth(
        SCREEN_UV,
        INV_PROJECTION_MATRIX
    );

    float water_depth = max(
        scene_depth - surface_view_depth,
        0.0
    );

    vec2 refraction_offset = ripple * refraction_strength;

    refraction_offset *= smoothstep(
        0.0,
        1.5,
        water_depth
    );

    vec2 refracted_uv = clamp(
        SCREEN_UV + refraction_offset,
        vec2(0.001),
        vec2(0.999)
    );

    float refracted_depth = get_linear_depth(
        refracted_uv,
        INV_PROJECTION_MATRIX
    );

    if (refracted_depth < surface_view_depth) {
        refracted_uv = SCREEN_UV;
    }

    vec3 refracted_color = texture(
        screen_texture,
        refracted_uv
    ).rgb;

    float absorption = 1.0 - exp(
        -water_depth * absorption_strength
    );

    vec3 water_color = mix(
        shallow_color.rgb,
        deep_color.rgb,
        absorption
    );

    float crest = smoothstep(
        wave_height * 0.5,
        wave_height * 1.5,
        wave_elevation
    );

    water_color = mix(
        water_color,
        crest_color.rgb,
        crest * crest_strength
    );

    float fresnel = pow(
        1.0 - clamp(
            dot(normalize(NORMAL), normalize(VIEW)),
            0.0,
            1.0
        ),
        5.0
    );

    float alpha = mix(
        shallow_alpha,
        1.0,
        absorption
    );

    alpha = mix(
        alpha,
        1.0,
        fresnel * fresnel_strength
    );

    ALBEDO = water_color;
    EMISSION = vec3(0.0);
    ALPHA = alpha;
    ROUGHNESS = roughness_value;
    METALLIC = 0.0;
    SPECULAR = 0.85;
}
