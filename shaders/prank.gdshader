shader_type canvas_item;
render_mode unshaded;
// Turns the finished picture upside down, or leaves only a circle of light. Used for a few seconds at a time.

uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear;
// 1 is normal, -1 upside down. In between, the picture is squeezed like a turning card.
uniform float turn = 1.0;
uniform float darkness = 0.0;
// The middle of the light in screen coordinates, and the size of the screen relative to its height.
uniform vec2 spot = vec2(0.5);
uniform float aspect = 1.78;
uniform float radius = 0.24;

void fragment() {
	float squeeze = abs(turn) < 0.02 ? 0.02 : turn;
	vec2 at = vec2(SCREEN_UV.x, 0.5 + (SCREEN_UV.y - 0.5) / squeeze);
	vec3 color = at.y < 0.0 || at.y > 1.0 ? vec3(0.07, 0.05, 0.16) : textureLod(screen, at, 0.0).rgb;
	float away = length((SCREEN_UV - spot) * vec2(aspect, 1.0));
	float shade = darkness * smoothstep(radius * 0.72, radius, away);
	COLOR = vec4(mix(color, vec3(0.02, 0.015, 0.07), shade), 1.0);
}
