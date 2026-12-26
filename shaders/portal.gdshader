shader_type canvas_item;
render_mode unshaded;
// The warm light inside an exit. UV covers the doorway.

uniform vec4 core_color : source_color;
uniform vec4 rim_color : source_color;

void fragment() {
	vec2 at = (UV - vec2(0.5, 0.62)) * vec2(1.0, 1.5);
	float away = length(at);
	float angle = atan(at.y, at.x);
	float swirl = sin(angle * 3.0 + away * 14.0 - TIME * 1.8) * 0.5 + 0.5;
	float glow = 1.0 - smoothstep(0.0, 0.85, away);
	vec3 color = mix(rim_color.rgb, core_color.rgb, clamp(glow + swirl * 0.22, 0.0, 1.0));
	COLOR = vec4(color, COLOR.a);
}
