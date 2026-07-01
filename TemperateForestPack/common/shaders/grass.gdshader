shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, diffuse_lambert, specular_toon, world_vertex_coords;

uniform vec3 base_color : source_color = vec3(1.0);
uniform vec3 tip_color : source_color = vec3(1.0);

uniform sampler2D alpha_mask : source_color;
uniform float alpha_threshold : hint_range(0.0, 1.0) = 0.5;
uniform float ambient_occlusion : hint_range(0.0, 1.0) = 1.0;

uniform vec3 variation_color : source_color;
uniform sampler2D variation_noise : source_color;
uniform float variation_strength : hint_range(0.0, 1.0) = 0.5;
uniform float variation_noise_scale : hint_range(0.01, 1.0) = 0.1;

global uniform float wind_strength;
global uniform float wind_speed;
global uniform vec2 wind_direction;

varying vec2 world_xz;

void fragment() {
	float noise_sample = texture(variation_noise, world_xz * variation_noise_scale).r;
	vec3 base_varied = mix(base_color, variation_color, noise_sample * variation_strength);
	vec3 tip_varied = mix(tip_color, variation_color, noise_sample * variation_strength);
	vec3 gradient = mix(base_varied, tip_varied, UV.y);
	
	ALBEDO = gradient;
	ALPHA = texture(alpha_mask, UV).a;
	ALPHA_SCISSOR_THRESHOLD = alpha_threshold;
	AO = ambient_occlusion;
	METALLIC = 0.0;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
	NORMAL = FRONT_FACING ? NORMAL : -NORMAL;
}

void vertex() {
	world_xz = VERTEX.xz;
	
	NORMAL = vec3(0.0, 1.0, 0.0);
	vec2 wind_dir = normalize(wind_direction);
	float mask = 1.0 - UV.y;
	
	vec2 scroll_uv = VERTEX.xz * 0.05 + wind_dir * TIME * wind_speed * 0.1;
	float noise_sample = sin(scroll_uv.x * TAU + TIME * wind_speed) * 0.5;
	float sway = noise_sample * wind_strength * 0.5;
	
	VERTEX.xz += wind_dir * sway * mask;
}