// The light of every world: the hero carries a lantern, and what it does not reach lies in the dusk of that world.
// WorldLight sets these values. Everything on the playing plane uses light_play, so one change here changes all of it.

/// Where the lantern is, in the coordinates of the level.
global uniform vec2 lantern_at;
/// Its colour. Alpha is its strength, 0 when nobody carries it.
global uniform vec4 lantern_light;
/// How far it shines, in units of the level.
global uniform float lantern_reach;
/// What the dusk does to colours out of reach. Alpha is how much of their own colour they keep.
global uniform vec4 dusk_tint;
/// The light of the sky on edges that face it. Alpha is its strength.
global uniform vec4 rim_light;
/// The direction to that light on screen, x to the right and y down.
global uniform vec2 rim_from;

/// A great hunter brings a light of its own: the lamp of a fish, the fire inside a tree. Where it is, its colour, and
/// how far it shines. Alpha is its strength, 0 when there is none.
global uniform vec2 beast_at;
global uniform vec4 beast_light;
global uniform float beast_reach;

/// The light of a hunter on something of the given colour at a place.
vec3 beast_glow(vec3 own, vec2 at) {
	float near = 1.0 - smoothstep(0.0, 1.0, distance(at, beast_at) / max(beast_reach, 1.0));
	return own * beast_light.rgb * (beast_light.a * near * near);
}

/// How strongly the lantern lights a place, from 0 to 1.
float lantern_share(vec2 at) {
	float far = distance(at, lantern_at) / max(lantern_reach, 1.0);
	float near = 1.0 - smoothstep(0.12, 1.0, far);
	return lantern_light.a * near * near * 0.8;
}

/// Things that shine by themselves keep shining in the dark: fire, glowing eyes, the tips of thorns, gold.
float glow_share(vec3 own) {
	float most = max(own.r, max(own.g, own.b));
	float least = min(own.r, min(own.g, own.b));
	return smoothstep(0.86, 0.99, most) * smoothstep(0.45, 0.7, (most - least) / max(most, 0.001));
}

/// The colour of something that never shines by itself, however bright it is: ground of honey or of coloured blocks.
vec3 light_ground(vec3 own, vec2 at) {
	float grey = dot(own, vec3(0.3, 0.59, 0.11));
	vec3 dim = mix(vec3(grey), own, dusk_tint.a) * dusk_tint.rgb;
	return mix(dim, own * lantern_light.rgb, lantern_share(at)) + beast_glow(own, at);
}

/// The colour of something on the playing plane at a place of the level.
vec3 light_play(vec3 own, vec2 at) {
	float grey = dot(own, vec3(0.3, 0.59, 0.11));
	// What can be touched keeps more of its light and colour in the dusk than the ground and the scenery, so that
	// nothing dangerous hides in it.
	vec3 dim = mix(vec3(grey), own, min(dusk_tint.a + 0.3, 1.0)) * min(dusk_tint.rgb * 1.75, vec3(1.0));
	dim = mix(dim, own, glow_share(own) * 0.85);
	return mix(dim, own * lantern_light.rgb, lantern_share(at)) + beast_glow(own, at);
}

/// Where to look in a picture to find out whether a point lies on an edge that faces the light of the sky: if the
/// picture is clearer there than here, it does. The step follows the picture however it is turned or mirrored.
vec2 rim_step(vec2 uv) {
	return (dFdx(uv) * rim_from.x + dFdy(uv) * rim_from.y) * 2.6;
}

/// The light of the sky on such an edge. [param here] and [param there] are how solid the picture is at both places.
vec3 rim_glow(float here, float there, vec2 at) {
	return rim_light.rgb * clamp(here - there, 0.0, 1.0) * rim_light.a * (1.0 - lantern_share(at) * 0.6);
}
