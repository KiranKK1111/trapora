shader_type canvas_item;
// Bends plants in the wind. UV.y is how far a point moves: 0 at the root, 1 at the tip.

uniform float strength = 5.0;
uniform float speed = 1.5;

void vertex() {
	float phase = VERTEX.x * 0.013;
	VERTEX.x += (sin(TIME * speed + phase) + 0.5 * sin(TIME * speed * 2.3 + phase * 3.1)) * strength * UV.y;
}
