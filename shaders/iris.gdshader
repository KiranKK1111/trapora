shader_type canvas_item;
render_mode unshaded;
// The dark closes in around one place, softly, like a light that goes out. Used between levels.

uniform vec4 cover_color : source_color;
uniform vec2 center_px;
uniform vec2 size_px = vec2(1920.0, 1080.0);
uniform float radius_px = 3000.0;

void fragment() {
	float away = distance(UV * size_px, center_px);
	float soft = 160.0 + radius_px * 0.5;
	COLOR = vec4(cover_color.rgb, smoothstep(radius_px - soft, radius_px, away));
}
