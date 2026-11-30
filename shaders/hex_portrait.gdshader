shader_type canvas_item;

uniform vec4 bg_color : source_color = vec4(0.06, 0.08, 0.16, 0.94);
uniform vec4 accent_color : source_color = vec4(0.0, 0.9, 1.0, 1.0);
uniform vec4 border_color : source_color = vec4(0.55, 0.50, 0.40, 1.0);
uniform float border_width = 0.075;
uniform float uv_zoom = 0.56;
uniform vec2 uv_offset = vec2(0.22, 0.04);
uniform float glow_strength = 0.25;

void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	p.x *= 0.870;
	vec2 q = abs(p);
	float d = max(q.x, q.x * 0.5 + q.y * 0.8660254) - 0.8660254;
	float mask = 1.0 - smoothstep(-0.025, 0.012, d);
	if (mask <= 0.001) {
		discard;
	}

	vec2 suv = UV * uv_zoom + uv_offset;
	vec4 spr = vec4(0.0);
	if (suv.x >= 0.0 && suv.x <= 1.0 && suv.y >= 0.0 && suv.y <= 1.0) {
		spr = texture(TEXTURE, suv);
	}

	float rad = clamp(1.0 - length(p) * 0.65, 0.0, 1.0);
	float vgrad = clamp(0.65 - p.y * 0.35, 0.2, 1.15);
	vec3 inner_bg = bg_color.rgb * vgrad + accent_color.rgb * (glow_strength * rad);
	vec3 col = mix(inner_bg, spr.rgb, spr.a);

	float rim_outer = smoothstep(-border_width - 0.012, -border_width + 0.006, d);
	float rim_dark = exp(-pow((d + border_width) / 0.014, 2.0));
	vec3 bevel_col = mix(border_color.rgb * 0.65, border_color.rgb * 1.25, clamp(0.5 - p.y * 0.45, 0.0, 1.0));
	col = mix(col, bevel_col, rim_outer);
	col = mix(col, vec3(0.03, 0.04, 0.08), rim_dark * 0.72);

	COLOR = vec4(col, mask);
}
