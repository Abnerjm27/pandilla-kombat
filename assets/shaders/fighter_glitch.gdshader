shader_type canvas_item;

uniform float glitch_strength : hint_range(0.0, 1.0) = 0.0;

varying vec4 v_modulate;

void vertex() {
	v_modulate = COLOR;
}

float hash12(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

void fragment() {
	float t = floor(TIME * 26.0);
	float band = floor(UV.y * 26.0);
	float rnd = hash12(vec2(band, t));
	float row_gate = step(1.0 - clamp(glitch_strength * 0.72, 0.0, 0.78), rnd);
	float tear = (hash12(vec2(band * 1.7 + 3.1, t)) - 0.5) * 0.095 * glitch_strength * row_gate;
	float chroma = (0.005 + 0.022 * glitch_strength) * (0.45 + 0.55 * row_gate);

	vec2 uv_mid = clamp(vec2(UV.x + tear, UV.y), vec2(0.0), vec2(1.0));
	vec2 uv_r = clamp(uv_mid + vec2(chroma, 0.0), vec2(0.0), vec2(1.0));
	vec2 uv_b = clamp(uv_mid - vec2(chroma, 0.0), vec2(0.0), vec2(1.0));

	vec4 c_mid = texture(TEXTURE, uv_mid);
	vec4 c_r = texture(TEXTURE, uv_r);
	vec4 c_b = texture(TEXTURE, uv_b);

	vec3 rgb = vec3(c_r.r, c_mid.g, c_b.b);
	float alpha = max(c_mid.a, max(c_r.a, c_b.a) * 0.42 * glitch_strength);

	if (row_gate > 0.5 && glitch_strength > 0.15) {
		float tint_sel = hash12(vec2(band + 9.0, t));
		vec3 gcol = (tint_sel < 0.34)
			? vec3(0.13, 0.96, 0.45)
			: ((tint_sel < 0.68) ? vec3(0.08, 0.78, 0.98) : vec3(0.92, 0.32, 0.96));
		rgb = mix(rgb, gcol, 0.36 * glitch_strength);
	}

	float scan = 1.0 - 0.14 * glitch_strength * step(0.5, fract(UV.y * 52.0 + TIME * 12.0));
	COLOR = vec4(rgb * scan, alpha) * v_modulate;
}
