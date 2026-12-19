shader_type canvas_item;
uniform int family;
uniform vec3 pigment:source_color;
uniform float motion;
uniform float strength;

void fragment(){
	vec4 tex = texture(TEXTURE,UV);
	vec2 p = UV - 0.5;
	float time = TIME * motion * 0.5;
	float diagonal = 0.65*p.x + 0.83*p.y;
	float shine = smoothstep(0.78,1.0,cos(diagonal*14.0-time*2.0));
	float fleck = fract(52.982*fract(dot(floor(UV*64.0),vec2(0.06711,0.00584))));
	vec3 base = mix(tex.rgb, pigment, 0.47);
	vec3 result = base;
	if (family==0) {
		result += 0.2*shine + 0.042*sin(438.0*p.y+5.0*fleck);
	} else if(family==1) {
		float cut = step(0.53,fract(UV.x*2.3+floor(UV.y*4.0)*0.43));
		result += vec3(-0.15+0.22*cut+0.32*shine);
	} else if(family==2) {
		float wave = sin(18.0*p.x+4.0*sin(8.0*p.y-time*2.0));
		result=mix(base,vec3(1.0,0.45,0.14),0.38+0.24*wave)+0.25*shine;
	} else if(family==3) {
		float ring=sin(23.0*length(p)+time*2.0+sin(7.0*p.x));
		result=mix(base,vec3(0.52,0.61,1.0),0.48+ring*0.22)+step(0.994,fleck)*0.5;
	} else {
		result += 0.1*sin(27.0*diagonal + sin(16.0*p.y)*2.1)+shine*0.2;
	}
	float mask=smoothstep(0.54,0.8,tex.g);
	COLOR=vec4(mix(tex.rgb,result,mask*strength),tex.a)*COLOR.a;
}
