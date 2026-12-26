shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;
// Slanted rays of light that slowly change, and darker corners, which lead the eye to the middle.
// Both in one pass, because phones pay for every layer that covers the whole screen. UV covers the screen.

uniform vec4 light_color : source_color = vec4(0.0);
uniform vec4 shade : source_color = vec4(0.03, 0.02, 0.1, 1.0);
uniform float darkness = 0.42;

void fragment() {
	vec2 away = (UV - 0.5) * vec2(1.25, 1.1);
	float dark = smoothstep(0.32, 0.86, length(away)) * darkness;
	vec3 color = shade.rgb * dark;
	if (light_color.a > 0.0 && UV.y < 0.92) {
		float across = UV.x * 1.78 + UV.y * 0.62;
		float rays = sin(across * 9.0 + TIME * 0.13) * 0.5 + sin(across * 17.0 - TIME * 0.21 + 1.7) * 0.3 + sin(across * 31.0 + TIME * 0.17) * 0.2;
		color += light_color.rgb * light_color.a * smoothstep(0.05, 0.95, rays) * (1.0 - smoothstep(0.1, 0.92, UV.y)) * (1.0 - dark);
	}
	COLOR = vec4(color, dark);
}
