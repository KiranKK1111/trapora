shader_type canvas_item;
render_mode unshaded;
// Darkens the corners, which leads the eye to the middle.

uniform vec4 shade : source_color = vec4(0.03, 0.02, 0.1, 1.0);
uniform float strength = 0.42;

void fragment() {
	vec2 away = (UV - 0.5) * vec2(1.25, 1.1);
	COLOR = vec4(shade.rgb, smoothstep(0.32, 0.86, length(away)) * strength);
}
