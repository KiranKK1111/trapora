shader_type canvas_item;
render_mode unshaded;
// Covers the screen except for a circle. Used between levels.

uniform vec4 cover_color : source_color;
uniform vec2 center_px;
uniform vec2 size_px = vec2(1920.0, 1080.0);
uniform float radius_px = 3000.0;

void fragment() {
	float away = distance(UV * size_px, center_px);
	COLOR = vec4(cover_color.rgb, smoothstep(radius_px - 3.0, radius_px, away));
}
