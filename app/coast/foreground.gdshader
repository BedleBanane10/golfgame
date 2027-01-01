shader_type spatial;
uniform vec4 ball_sphere;

void fragment() {
	// Only discard rays that hit the ball behind this fragment.
	vec3 center = (VIEW_MATRIX * vec4(ball_sphere.xyz,1.0)).xyz;
	vec3 ray = normalize(VERTEX);
	vec3 offset = center - ray * dot(center,ray);
	if (PROJECTION_MATRIX[3][3] == 0.0 && VERTEX.z > center.z && dot(offset,offset) < ball_sphere.w * ball_sphere.w) {
		discard;
	}
	ALBEDO = COLOR.rgb;
}
