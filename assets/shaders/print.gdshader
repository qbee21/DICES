shader_type canvas_item;
uniform sampler2D screen : hint_screen_texture, filter_linear, repeat_disable;
uniform bool grain;
uniform bool crt;
uniform int look;
uniform bool chroma;
void fragment(){
	vec2 p=SCREEN_UV-0.5;
	float r=dot(p,p);
	vec2 uv=SCREEN_UV + (crt ? 0.003*r*p : vec2(0.0));
	vec3 c=texture(screen,uv).rgb;
	if(chroma){
		c.r=texture(screen,uv+vec2(0.00055*r,0.0)).r;
		c.b=texture(screen,uv-vec2(0.00055*r,0.0)).b;
	}
	if(look>0){
		float strength=smoothstep(0.005,0.12,c.g-c.r)*(1.0-smoothstep(0.30,0.64,c.g));
		vec3 hue=look==1?vec3(0.55,0.66,1.14):(look==2?vec3(1.0,0.61,1.01):(look==3?vec3(1.11,0.73,0.50):vec3(0.50,0.97,1.15)));
		c=mix(c,c.g*hue,strength);
	}
	if(crt) c=c*(1.025-0.26*r+0.021*sin(FRAGCOORD.y*3.14159))+0.024*c*c;
	if(grain) c+=0.038*(fract(52.982*fract(dot(FRAGCOORD.xy,vec2(0.06711,0.00584))))-0.5);
	COLOR=vec4(c,1.0);
}
