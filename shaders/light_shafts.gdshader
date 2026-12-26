shader_type canvas_item;
render_mode unshaded, blend_add;
// Slanted rays of light that slowly change. UV covers the screen.

uniform vec4 light_color : source_color;
uniform float strength = 0.16;

void fragment() {
	float across = UV.x * 1.78 + UV.y * 0.62;
	float rays = sin(across * 9.0 + TIME * 0.13) * 0.5 + sin(across * 17.0 - TIME * 0.21 + 1.7) * 0.3 + sin(across * 31.0 + TIME * 0.17) * 0.2;
	float light = smoothstep(0.05, 0.95, rays) * (1.0 - smoothstep(0.1, 0.92, UV.y));
	COLOR = vec4(light_color.rgb, light * strength);
}
