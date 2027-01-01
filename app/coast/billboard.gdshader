shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D sprite : source_color, filter_nearest;
uniform vec4 ball_sphere;

void vertex() {
	MODELVIEW_MATRIX = mat4(vec4(1.,0.,0.,0.), vec4(0.,1.,0.,0.),
		vec4(0.,0.,1.,0.), VIEW_MATRIX * MODEL_MATRIX[3]);
}
void fragment() {
	vec3 center = (VIEW_MATRIX * vec4(ball_sphere.xyz,1.0)).xyz;
	vec3 ray = normalize(VERTEX);
	vec3 offset = center - ray * dot(center,ray);
	if (VERTEX.z > center.z && dot(offset,offset) < ball_sphere.w * ball_sphere.w) {
		discard;
	}
	vec4 pixel = texture(sprite,UV) * COLOR;
	ALBEDO = pixel.rgb;
	ALPHA = pixel.a;
}
