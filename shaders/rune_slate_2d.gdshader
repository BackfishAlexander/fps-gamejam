shader_type canvas_item;

uniform sampler2D slate_texture : source_color, filter_nearest, repeat_disable;
uniform sampler2D rune_icon : source_color, hint_default_black, filter_linear, repeat_disable;
uniform vec4 rune_color : source_color = vec4(0.22, 0.82, 1.0, 1.0);
uniform float icon_scale : hint_range(0.3, 1.0, 0.01) = 0.68;
uniform float glow_intensity : hint_range(0.0, 3.0, 0.05) = 1.4;
uniform float phase_offset = 0.0;

varying vec4 v_modulate;

float sample_icon(vec2 uv) {
	vec2 iuv = (uv - 0.5) / icon_scale + 0.5;
	if (iuv.x <= 0.0 || iuv.x >= 1.0 || iuv.y <= 0.0 || iuv.y >= 1.0) {
		return 0.0;
	}
	vec4 tex = texture(rune_icon, iuv);
	float luma = dot(tex.rgb, vec3(0.299, 0.587, 0.114));
	return smoothstep(0.18, 0.82, luma * tex.a);
}

void vertex() {
	v_modulate = COLOR;
}

void fragment() {
	vec4 slate = texture(slate_texture, UV);
	if (slate.a <= 0.01) {
		COLOR = vec4(0.0);
	} else {
		float rune = sample_icon(UV);
		float bevel_shadow = sample_icon(UV + vec2(0.014, 0.014)) * (1.0 - rune);
		float bevel_hi = sample_icon(UV - vec2(0.014, 0.014)) * (1.0 - rune);

		float halo = 0.0;
		for (int i = 0; i < 8; i++) {
			float a = float(i) * (TAU / 8.0);
			halo += sample_icon(UV + vec2(cos(a), sin(a)) * 0.055);
		}
		halo /= 8.0;

		float pulse = 1.0 + sin(TIME * 2.2 + phase_offset) * 0.12;
		float crack = 1.0 - smoothstep(0.04, 0.15, dot(slate.rgb, vec3(0.333)));
		vec3 hot_core = mix(rune_color.rgb, vec3(1.0, 0.98, 0.95), 0.55);

		vec3 col = slate.rgb;
		col *= 1.0 - bevel_shadow * 0.65;
		col += vec3(0.18) * bevel_hi;
		col = mix(col, col * 0.15, rune * 0.85);
		col += mix(rune_color.rgb, hot_core, rune * 0.75) * rune * glow_intensity * pulse;
		col += rune_color.rgb * (halo * 0.55 + crack * halo * 1.1) * glow_intensity * pulse;
		col = col / (vec3(1.0) + col * 0.22) * 1.22;

		COLOR = vec4(col * v_modulate.rgb, slate.a * v_modulate.a);
	}
}
