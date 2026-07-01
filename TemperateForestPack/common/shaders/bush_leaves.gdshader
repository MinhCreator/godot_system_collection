shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, diffuse_lambert, world_vertex_coords;

uniform vec3 base_color : source_color = vec3(1.0);
uniform sampler2D alpha_mask : source_color;
uniform float alpha_threshold : hint_range(0.0, 1.0) = 0.5;
uniform float ambient_occlusion : hint_range(0.0, 1.0) = 1.0;

global uniform float wind_strength;
global uniform float wind_speed;
global uniform vec2 wind_direction;


void fragment() {
	ALBEDO = base_color.rgb;
	ALPHA = texture(alpha_mask, UV).a;
	ALPHA_SCISSOR_THRESHOLD = alpha_threshold;
	AO = ambient_occlusion;
	METALLIC = 0.0;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
	
	NORMAL = FRONT_FACING ? NORMAL : -NORMAL;
}


void vertex() {
	vec2 wind_dir = normalize(wind_direction);
	float mask = 1.0 - UV.y;
	float variation = fract(NODE_POSITION_WORLD.x + NODE_POSITION_WORLD.z);
	
	vec2 scroll_uv = VERTEX.xz * 0.05 + wind_dir * TIME * wind_speed * 0.1;
	float noise_sample = sin(scroll_uv.x * TAU + TIME * wind_speed * variation);
	float sway = noise_sample * wind_strength * 0.5;
	
	VERTEX.xz += wind_dir * sway * mask;
}
