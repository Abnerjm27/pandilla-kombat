shader_type canvas_item;

uniform float turn_t : hint_range(0.0, 1.0) = 0.0;
uniform float fold_side = 1.0;

void fragment() {
	float dist_from_spine = (fold_side > 0.0) ? UV.x : (1.0 - UV.x);
	float arch = sin(turn_t * 3.14159265);

	// 3D foreshortening curve: outer corner lifts upward & inward slightly while turning
	vec2 warped_uv = UV;
	warped_uv.y = (UV.y - 0.5) * (1.0 - 0.14 * arch * dist_from_spine) + 0.5 - 0.045 * arch * dist_from_spine;

	if (warped_uv.y < 0.0 || warped_uv.y > 1.0 || warped_uv.x < 0.0 || warped_uv.x > 1.0) {
		discard;
	}

	vec4 tex = texture(TEXTURE, warped_uv);
	float arch_crest = sin(dist_from_spine * 3.14159265);
	float spine_shadow = smoothstep(0.0, 0.14, dist_from_spine);
	vec3 lit = tex.rgb * mix(0.74, 1.0, spine_shadow) + vec3(0.14, 0.11, 0.07) * arch * arch_crest;

	COLOR = vec4(clamp(lit, 0.0, 1.0), tex.a);
}
