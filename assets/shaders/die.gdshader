shader_type canvas_item;
render_mode unshaded;
#include "res://assets/shaders/block_ink.gdshaderinc"

uniform int mark;
uniform int value=1;

varying vec4 tint;
void vertex() { tint=COLOR; }

void fragment() {
	vec2 p=(UV-vec2(.5,.464))*1.077;
	float aa=.68*fwidth(p.x);
	float edge=length(max(abs(p)-.328,vec2(0.)));
	vec3 c=print_ink(p,mark,aa,motion ? TIME : 0.);
	c=pips(c,p,value,mark,aa);
	float shadow=length(max(abs(p-vec2(0.,.068))-.328,vec2(0.)));
	c=mix(c,mix(shade_tone,INK,smoothstep(.115-aa,.115+aa,shadow)),smoothstep(.120-aa,.120+aa,edge));
	c=mix(c,INK,stripe(edge-.135,.015,aa));
	COLOR=tint*vec4(c,1.-smoothstep(.15-aa,.15+aa,min(edge,shadow)));
}
