shader_type canvas_item;
render_mode unshaded;
// Bubbles that rise from the ground to the surface, again and again. COLOR.r is the moment, COLOR.g the speed, COLOR.b the size.

uniform float height = 400.0;

varying vec2 corner;
varying float fade;

void vertex() {
	corner = UV * 2.0 - 1.0;
	float share = fract(TIME * mix(0.05, 0.13, COLOR.g) + COLOR.r);
	float size = mix(3.0, 9.0, COLOR.b) * (0.6 + 0.5 * share);
	VERTEX += vec2(sin(share * 22.0 + COLOR.r * 50.0) * 9.0, -share * height) + corner * size;
	fade = smoothstep(0.0, 0.08, share) * smoothstep(1.0, 0.96, share);
}

void fragment() {
	float r = length(corner);
	float rim = smoothstep(1.0, 0.86, r) * smoothstep(0.45, 0.95, r);
	float spark = smoothstep(0.3, 0.12, length(corner - vec2(-0.35, -0.4)));
	COLOR = vec4(vec3(0.88, 0.98, 1.0), clamp(rim * 0.6 + spark + 0.08 * step(r, 0.95), 0.0, 1.0) * fade);
}
