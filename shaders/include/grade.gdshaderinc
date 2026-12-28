// The colours of the scenery behind the level. Every world is graded to two tones of its own and fades into its air
// with the distance, so all worlds share one look and each keeps its own mood. WorldLight sets these values.

/// The tone of dark parts. Alpha is how strongly the picture takes the two tones.
global uniform vec4 grade_shadow;
/// The tone of bright parts. Alpha is how much of the original colours is left.
global uniform vec4 grade_light;
/// The colour of the air. Alpha is how much of it lies before the farthest layer.
global uniform vec4 grade_air;

/// [param behind] is 0 just behind the level and 1 at the sky.
vec3 grade_scene(vec3 own, float behind) {
	float grey = dot(own, vec3(0.3, 0.59, 0.11));
	// Middle tones lean towards the dark tone, which makes a bright day a moody one.
	vec3 toned = mix(grade_shadow.rgb, grade_light.rgb, pow(smoothstep(0.0, 1.0, grey), 1.7));
	own = mix(vec3(grey), own, grade_light.a);
	own = mix(own, toned, grade_shadow.a);
	// More contrast, as on film: dark parts sink, bright parts stay.
	own *= mix(0.5, 1.05, smoothstep(0.1, 0.9, grey));
	return mix(own, grade_air.rgb, clamp(behind * grade_air.a, 0.0, 1.0));
}
