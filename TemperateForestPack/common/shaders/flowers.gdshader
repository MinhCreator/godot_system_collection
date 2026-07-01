shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, diffuse_lambert, specular_toon;

uniform sampler2D gradient : source_color;
uniform sampler2D alpha_mask : source_color;
uniform float alpha_threshold : hint_range(0.0, 1.0) = 0.5;
uniform float ambient_occlusion : hint_range(0.0, 1.0) = 1.0;

uniform bool radial = false;
uniform float gradient_radius : hint_range(0.01, 2.0) = 0.5;


void fragment() {
	float t;
	
	if (radial) {
		float dist = distance(UV, vec2(0.5, 0.5));
		t = clamp(dist / gradient_radius, 0.0, 1.0);
	} else {
		t = UV.y;
	}
	
	ALBEDO = texture(gradient, vec2(t, 0.5)).rgb;
	ALPHA = texture(alpha_mask, UV).a;
	ALPHA_SCISSOR_THRESHOLD = alpha_threshold;
	AO = ambient_occlusion;
	METALLIC = 0.0;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
	NORMAL = FRONT_FACING ? NORMAL : -NORMAL;
}


void vertex() {
	NORMAL = vec3(0.0, 1.0, 0.0);
}
