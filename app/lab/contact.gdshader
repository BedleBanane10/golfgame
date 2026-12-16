shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;

uniform vec3 foot;
uniform float radius;
uniform float strength;
varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float r = distance(world.xz, foot.xz) / radius;
	// Allow uphill fragments within the footprint, but never project onto a roof.
	if (r >= 1.0 || world.y > foot.y + radius * r) discard;
	ALBEDO = vec3(0.012, 0.024, 0.02);
	ALPHA = strength * (1.0 - smoothstep(0.32, 1.0, r));
}
