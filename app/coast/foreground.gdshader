shader_type spatial;
uniform vec2 shadow_uv;
uniform float ball_depth;

void fragment() {
	// Only cut elevated geometry between the eye and the ball's footprint.
	float height = (INV_VIEW_MATRIX * vec4(VERTEX,1.0)).y;
	if (height > 0.08 && -VERTEX.z < ball_depth-0.35 &&
			length((SCREEN_UV-shadow_uv)*VIEWPORT_SIZE) < 19.0) {
		discard;
	}
	ALBEDO = COLOR.rgb;
}
