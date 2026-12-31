shader_type spatial;
varying vec3 local;
void vertex() { local = VERTEX; }
void fragment() {
	vec3 n = normalize(local);
	// A staggered lattice on the sphere, with fewer cups at the poles.
	float row = round(asin(clamp(n.y,-1.0,1.0))*6.0);
	float latitude = row/6.0;
	float count = round(36.0*cos(latitude));
	float phase = atan(n.z,n.x)*count/TAU + mod(row,2.0)*0.5;
	vec2 uv = vec2(fract(phase+0.5)-0.5,asin(clamp(n.y,-1.0,1.0))*6.0-row);
	float cup = (1.0-smoothstep(0.18,0.44,length(uv)))*(1.0-smoothstep(0.4,1.3,fwidth(phase)));
	NORMAL_MAP = vec3(vec2(0.5)-uv*cup,1.0);
	ALBEDO = vec3(1.0,0.99,0.96)*(1.0-0.19*cup);
	ALBEDO *= mix(vec3(0.34,0.47,0.53),vec3(1.0),smoothstep(0.12,0.61,dot(NORMAL,VIEW)));
	ROUGHNESS = 0.88;
}
