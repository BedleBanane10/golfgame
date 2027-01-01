shader_type spatial;
uniform vec2 ball_uv;
uniform float ball_depth;
uniform float cut_radius;

void fragment() {
	// Only cut elevated geometry between the eye and the projected ball.
	float height = (INV_VIEW_MATRIX * vec4(VERTEX,1.0)).y;
	if (height > 0.08 && -VERTEX.z < ball_depth-0.35 &&
			length((SCREEN_UV-ball_uv)*VIEWPORT_SIZE) < cut_radius) {
		discard;
	}
	ALBEDO = COLOR.rgb;
}
