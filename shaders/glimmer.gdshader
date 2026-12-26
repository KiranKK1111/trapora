shader_type canvas_item;
render_mode unshaded;
// Glimmers bob in a wave from left to right. Every glimmer stays within its own 60 pixel cell.

void vertex() {
	float phase = floor(VERTEX.x / 60.0) * 0.55;
	VERTEX.y += sin(TIME * 3.2 - phase) * 4.5;
	COLOR.rgb *= 0.86 + 0.14 * sin(TIME * 5.0 - phase * 1.7);
}
