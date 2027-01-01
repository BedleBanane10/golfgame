shader_type spatial;
render_mode unshaded;
varying vec2 coast;
void vertex(){ coast = (MODEL_MATRIX * vec4(VERTEX,1.0)).xz; }
void fragment(){
	vec2 p=floor(coast*2.5)/2.5;
	float ripple=sin(p.y*2.4+TIME+sin(p.x*.55+TIME*.4))+sin(p.x*.84+p.y*.73-TIME*.65);
	vec3 sea=mix(vec3(.025,.32,.43),vec3(.06,.74,.75),clamp(1.1-abs(p.y-22.)*.027,0.,1.));
	ALBEDO=sea+step(1.,ripple)*.09+step(1.86,ripple)*.38;
}
