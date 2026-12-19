shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx;
uniform vec3 paint : source_color;
uniform int finish = 0;
varying vec3 world;
float noise21(vec2 a) {
	a=fract(a*vec2(.1031,.1030));
	a+=dot(a,a.yx+33.33);
	return fract((a.x+a.y)*a.x);
}
float band(float x, float half_width) {
	float aa=max(.0006,fwidth(x)*.68);
	return 1.-smoothstep(half_width-aa,half_width+aa,abs(x));
}
void vertex() {
	if (finish==4) {
		vec3 inner=clamp(VERTEX,vec3(-.406),vec3(.406));
		NORMAL=normalize(VERTEX-inner);
		VERTEX=inner+NORMAL*.094;
	}
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment() {
	vec3 c=paint;
	ROUGHNESS=.78;
	SPECULAR=.22;
	if (finish==1) {
		float x=world.x;
		float y=world.y+world.z;
		float w=y*19.+.31*sin(x*2.+y)+.65*sin(y*5.+sin(x*.7));
		c*=.88+.09*cos(w)+.055*cos(w*2.35)+.035*sin(w*5.);
		ROUGHNESS=.52;
	} else if(finish==2) {
		ROUGHNESS=.27;
		METALLIC=.28;
		SPECULAR=.58;
		c*=.92+.19*pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),2.);
	} else if (finish==3) {
		vec2 p=world.xz;
		float grain=noise21(floor(p*131.))-.5;
		float r=length(p);
		float a=atan(p.y,p.x);
		float weave=sin(100.*p.x+85.*p.y)*.012;
		float inlay=band(r-2.37,.012)+band(r-2.27,.009)+band(r-1.68,.012);
		inlay+=band(r-1.93-.21*abs(cos(a*8.)),.015);
		inlay+=band(abs(p.x)+abs(p.y)-1.44,.016)+band(abs(p.x)+abs(p.y)-1.20,.01);
		inlay+=band(r-.68,.012)+band(r-.32,.012);
		vec2 q=abs(p);
		inlay+=band(max(q.x/7.04,q.y/2.95)-.96,.002);
		inlay+=band(max(q.x/7.04,q.y/2.95)-.927,.0018);
		inlay+=band(abs(q.x-6.46)+abs(q.y-2.53)-.28,.018);
		c*=1.08+weave+grain*.08-.34*smoothstep(.35,1.05,length(p/vec2(8.,4.)));
		c=mix(c,vec3(.89,.71,.37),min(1.,inlay)*(.23+.4*smoothstep(5.1,7.,q.x)));
		ROUGHNESS=1.;
	} else if(finish==5) {
		EMISSION=c*.93;
		c*=.22;
	} else if(finish==6) {
		vec2 q=abs(fract(vec2((world.x+world.z)*.92,world.y*.64))-.5);
		c=mix(c,vec3(.22,.37,.31),.44*band(q.x+q.y-.42,.013));
	} else if(finish==7) {
		float t=clamp(world.y/10.,0.,1.);
		c=mix(vec3(.08,.72,.72),vec3(.11,.12,.34),t);
		c+=vec3(.12,.28,.16)*pow(abs(cos(world.x*3.14)),18.);
		EMISSION=c*.86;
		c*=.23;
	}
	ALBEDO=c;
}
