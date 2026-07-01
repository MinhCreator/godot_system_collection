shader_type spatial;
render_mode diffuse_lambert, specular_toon;

uniform sampler2D albedo_map : source_color;
uniform float metallic: hint_range(0.0, 1.0) = 0.0;
uniform float specular: hint_range(0.0, 1.0) = 0.0;
uniform float roughness: hint_range(0.0, 1.0) = 1.0;
uniform sampler2D normal_map : hint_normal;
uniform float normal_map_strength: hint_range(0.0, 2.0) = 1.0;


void fragment() {
	ALBEDO = texture(albedo_map, UV).rgb;
	METALLIC = metallic;
	SPECULAR = specular;
	ROUGHNESS = roughness;
	NORMAL_MAP = texture(normal_map, UV).rgb;
	NORMAL_MAP_DEPTH = normal_map_strength;
}