shader_type spatial;
render_mode unshaded, cull_disabled;
// Writes which tint and how much glow a point has.

void fragment() {
	ALBEDO = pow(vec3(COLOR.r, COLOR.b, 0.0), vec3(2.2));
}
