shader_type canvas_item;
render_mode unshaded;
// Light on a hero. UV says how far a point leans away from the viewer, as if every part of the body were round.
// The wisp lights the side it floats on, the sky lights the edges, and the rest takes the dusk of the world.
#include "res://shaders/include/light.gdshaderinc"

/// The light of the world, and how strongly it colours everything.
uniform vec4 air : source_color = vec4(1.0, 1.0, 1.0, 0.0);

/// What lies on the hero, such as stone or soot. Alpha is how much it covers. The light falls on it too.
uniform vec4 cover : source_color = vec4(0.0);

varying vec2 lean;
varying vec4 own;
varying vec2 place;

void vertex() {
	own = COLOR;
	// The light stays where it is when the hero turns around or tumbles.
	vec2 turned = (MODEL_MATRIX * vec4(UV, 0.0, 0.0)).xy;
	lean = length(turned) > 0.0001 ? normalize(turned) * length(UV) : vec2(0.0);
	place = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	vec2 flat_lean = lean * min(1.0, 0.96 / max(length(lean), 0.0001));
	vec3 normal = vec3(flat_lean, sqrt(1.0 - dot(flat_lean, flat_lean)));
	vec2 to_wisp = lantern_at - place;
	float near = lantern_share(place) / 0.8;
	vec3 sun = normalize(mix(vec3(0.5, -0.72, 0.48), vec3(normalize(to_wisp + vec2(0.0, -20.0)) * 0.85, 0.52), near));
	float lit = smoothstep(-0.45, 0.95, dot(normal, sun));
	float grey = dot(own.rgb, vec3(0.3, 0.59, 0.11));
	vec3 base = mix(own.rgb, cover.rgb * (0.55 + 0.75 * grey), cover.a);
	// The dark side takes the colour of the dusk, the bright side the warmth of the wisp.
	vec3 dark = mix(vec3(0.58, 0.51, 0.69), dusk_tint.rgb * 2.1, 0.5);
	vec3 bright = mix(vec3(1.1, 1.08, 1.04), lantern_light.rgb * 1.08, near);
	vec3 color = base * mix(dark, bright, lit) * mix(0.62, 1.0, near);
	color += base * 0.35 * pow(max(dot(normal, normalize(sun + vec3(0.0, 0.0, 1.0))), 0.0), 26.0) * near;
	// The sky behind shines around the edges.
	float rim = pow(1.0 - normal.z, 2.2) * max(dot(normal.xy, rim_from) + 0.25, 0.0);
	color += rim_light.rgb * rim * 0.75 * rim_light.a;
	color += beast_glow(base, place) * 0.8;
	color = mix(color, color * air.rgb * 1.25, air.a);
	COLOR = vec4(color, own.a);
}
