shader_type canvas_item;
render_mode unshaded;
// The letters of the name: warm white, a little gold at the foot, and a band of light that passes now and then.

uniform vec4 lower : source_color = vec4(1.0, 0.8, 0.36, 1.0);
uniform float letter_height = 120.0;

varying float height;

void vertex() {
	height = clamp(-VERTEX.y / letter_height, 0.0, 1.0);
}

void fragment() {
	vec3 color = mix(lower.rgb, COLOR.rgb, smoothstep(-0.1, 0.5, height));
	float band = fract(TIME * 0.11) * 3.4 - 0.9;
	float shine = 1.0 - smoothstep(0.0, 0.05, abs(SCREEN_UV.x + SCREEN_UV.y * 0.35 - band));
	COLOR = vec4(color + shine * 0.3, COLOR.a);
}
