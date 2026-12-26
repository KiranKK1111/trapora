shader_type canvas_item;
render_mode unshaded;
// One picture of a creature that bends like something alive. The head is on the right and stays calm.

uniform vec2 grid = vec2(1.0);
uniform float wiggle = 0.0;
uniform float pace = 7.0;
uniform float waves = 4.5;

varying vec4 own;

void vertex() {
	own = COLOR;
}

void fragment() {
	vec2 cell = floor(UV * grid);
	vec2 at = fract(UV * grid);
	at.y += sin(at.x * waves + TIME * pace) * wiggle * pow(1.0 - at.x, 1.4);
	vec4 t = texture(TEXTURE, (cell + clamp(at, 0.003, 0.997)) / grid);
	COLOR = vec4(t.rgb * own.rgb, t.a * own.a);
}
