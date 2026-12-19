shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx;
uniform vec3 enamel : source_color = vec3(1.,.945,.78);
uniform vec3 faces_a = vec3(1.,2.,3.);
uniform vec3 faces_b = vec3(4.,5.,6.);
uniform float ink_strength = 1.;
varying vec3 local;
varying vec3 axis;

void vertex() {
	// Rounded edge, with identical positions and normals on adjacent faces.
	axis = NORMAL;
	vec3 inner = clamp(VERTEX, vec3(-.355), vec3(.355));
	NORMAL = normalize(VERTEX - inner);
	VERTEX = inner + NORMAL * .145;
	local = VERTEX;
}

float pip(vec2 p, vec2 center) {
	return length(p - center);
}

void fragment() {
	vec2 p = local.xz;
	float n = axis.y > 0. ? faces_a.x : faces_b.z;
	if (abs(axis.z) > .5) {
		p = local.xy;
		n = axis.z > 0. ? faces_a.y : faces_b.y;
	} else if (abs(axis.x) > .5) {
		p = local.zy;
		n = axis.x > 0. ? faces_a.z : faces_b.x;
	}
	float d = 1.;
	if (n==1. || n==3. || n==5.) d=length(p);
	if (n>=2.) d=min(d,min(pip(p,vec2(.228)),pip(p,vec2(-.228))));
	if (n>=4.) d=min(d,pip(abs(p),vec2(.228)));
	if (n==6.) d=min(d,pip(abs(p),vec2(.228,0.)));
	float radius=n==1. ? .148 : .082;
	float aa=max(.002,fwidth(d)*.7);
	float mark=1.-smoothstep(radius-aa,radius+aa,d);
	vec3 ink=n==1. ? vec3(.96,.075,.035) : vec3(.006,.021,.025);
	float lip=1.-smoothstep(.0,.015,abs(d-radius));
	ALBEDO=mix(enamel,ink,mark)*ink_strength*(1.-lip*.28);
	ROUGHNESS=mix(.37,.69,mark);
	SPECULAR=.32;
}
