shader_type canvas_item;

uniform float split_x : hint_range(0.0, 1.0) = 0.5;
uniform float invert_sides = 0.0;
uniform float slant = 0.055;
uniform float rift_amp = 0.016;
uniform float seam_width = 0.015;
uniform vec4 col_p1 : source_color = vec4(0.0, 0.9, 1.0, 1.0);
uniform vec4 col_p2 : source_color = vec4(1.0, 0.25, 0.35, 1.0);

void fragment() {
	float jagged = sin(UV.y * 28.0 + TIME * 11.0) * 0.55
		+ cos(UV.y * 64.0 - TIME * 17.0) * 0.30
		+ sin(UV.y * 120.0 + TIME * 23.0) * 0.15;
	float bx = split_x + (UV.y - 0.5) * slant + jagged * rift_amp;
	float d = UV.x - bx;
	float abs_d = abs(d);

	vec4 p2_tex = texture(TEXTURE, UV);
	float right_mask = (invert_sides < 0.5)
		? smoothstep(-0.0025, 0.0025, d)
		: smoothstep(0.0025, -0.0025, d);
	vec4 base_col = vec4(p2_tex.rgb, p2_tex.a * right_mask);

	float outer_w = seam_width * 2.6;
	if (abs_d < outer_w) {
		float pulse = 0.85 + 0.15 * sin(TIME * 20.0 + UV.y * 36.0);
		float glow = pow(clamp(1.0 - abs_d / outer_w, 0.0, 1.0), 1.8) * pulse;
		float core = smoothstep(seam_width * 0.42, 0.0, abs_d);
		vec3 left_col = (invert_sides < 0.5) ? col_p1.rgb : col_p2.rgb;
		vec3 right_col = (invert_sides < 0.5) ? col_p2.rgb : col_p1.rgb;
		vec3 side_col = d < 0.0 ? left_col : right_col;
		vec3 seam_rgb = mix(side_col, vec3(1.0, 0.98, 0.92), core * 0.88);
		float seam_a = clamp(glow * 0.92 + core, 0.0, 1.0);
		base_col.rgb = mix(base_col.rgb, seam_rgb, seam_a);
		base_col.a = max(base_col.a, seam_a);
	}

	COLOR = base_col;
}
