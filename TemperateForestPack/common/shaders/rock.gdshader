shader_type spatial;
render_mode diffuse_lambert, specular_toon;

uniform vec3 albedo : source_color = vec3(1.0);
uniform sampler2D albedo_map : source_color;
uniform float metallic: hint_range(0.0, 1.0) = 0.5;
uniform float specular: hint_range(0.0, 1.0) = 0.0;
uniform float roughness: hint_range(0.0, 1.0) = 1.0;
uniform sampler2D normal_map : hint_normal;
uniform float normal_map_strength: hint_range(0.0, 2.0) = 1.0;

uniform vec3 uv_scale = vec3(1.0);
uniform vec3 uv_offset = vec3(0.0);

varying vec3 uv_triplanar_pos;
varying vec3 uv_power_normal;


vec4 triplanar_texture(sampler2D p_sampler, vec3 p_weights, vec3 p_triplanar_pos) {
	vec4 samp = vec4(0.0);
	samp += texture(p_sampler, p_triplanar_pos.xy) * p_weights.z;
	samp += texture(p_sampler, p_triplanar_pos.xz) * p_weights.y;
	samp += texture(p_sampler, p_triplanar_pos.zy * vec2(-1.0, 1.0)) * p_weights.x;
	return samp;
}


void fragment() {
	vec4 albedo_tex = triplanar_texture(albedo_map, uv_power_normal, uv_triplanar_pos);
	ALBEDO = albedo_tex.rgb * albedo.rgb;
	METALLIC = metallic;
	SPECULAR = specular;
	ROUGHNESS = roughness;
	vec4 normal_tex = triplanar_texture(normal_map, uv_power_normal, uv_triplanar_pos);
	NORMAL_MAP = normal_tex.rgb;
	NORMAL_MAP_DEPTH = normal_map_strength;
}


void vertex() {
	uv_power_normal = pow(abs(NORMAL), vec3(1.0));
	uv_triplanar_pos = VERTEX * uv_scale + uv_offset;
	uv_power_normal /= dot(uv_power_normal, vec3(1.0));
	uv_triplanar_pos *= vec3(1.0, -1.0, 1.0);
}
