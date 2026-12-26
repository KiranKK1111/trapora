shader_type canvas_item;
render_mode unshaded;
// Fills the letters with a gradient and lets a band of light pass over them now and then.

uniform vec4 upper : source_color = vec4(1.0, 0.99, 0.9, 1.0);
uniform vec4 lower : source_color = vec4(1.0, 0.72, 0.36, 1.0);
uniform float letter_height = 150.0;

varying float height;

void vertex() {
	height = clamp(-VERTEX.y / letter_height, 0.0, 1.0);
}

void fragment() {
	vec3 color = mix(lower.rgb, upper.rgb, smoothstep(0.08, 0.72, height));
	float band = fract(TIME * 0.16) * 3.0 - 0.7;
	float shine = 1.0 - smoothstep(0.0, 0.07, abs(SCREEN_UV.x + SCREEN_UV.y * 0.35 - band));
	COLOR = vec4(color + shine * 0.55, COLOR.a);
}
