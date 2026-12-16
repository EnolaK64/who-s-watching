shader_type canvas_item;

uniform vec4 glow_color : source_color = vec4(0.36, 0.88, 0.9, 1.0);
uniform float hover : hint_range(0.0, 1.0) = 0.0;   // 1 = souris dessus
uniform float idle : hint_range(0.0, 1.0) = 0.35;   // force de la pulsation au repos
uniform float radius = 16.0;                        // taille de la lueur, en pixels de l'image

float alpha_at(sampler2D tex, vec2 uv) {
	if (uv.x < 0.0 || uv.y < 0.0 || uv.x > 1.0 || uv.y > 1.0) {
		return 0.0;
	}
	return texture(tex, uv).a;
}

void fragment() {
	vec4 base = texture(TEXTURE, UV);
	float glow = 0.0;
	for (int ring = 1; ring <= 4; ring++) {
		for (int i = 0; i < 16; i++) {
			float angle = TAU * float(i) / 16.0;
			vec2 offset = vec2(cos(angle), sin(angle)) * radius * float(ring) / 4.0;
			glow += alpha_at(TEXTURE, UV + offset * TEXTURE_PIXEL_SIZE);
		}
	}
	glow = clamp(glow / 64.0 * 3.0, 0.0, 1.0);
	float pulse = idle * (0.5 + 0.5 * sin(TIME * 3.0));
	float strength = max(hover, pulse);
	vec3 lit = base.rgb * (1.0 + 0.25 * hover);
	COLOR.rgb = mix(glow_color.rgb, lit, base.a);
	COLOR.a = max(base.a, glow * strength * glow_color.a);
}
