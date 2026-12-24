shader_type spatial;
render_mode unshaded;
#include "res://assets/shaders/block_ink.gdshaderinc"

uniform vec3 faces_a=vec3(1.,2.,3.);
uniform vec3 faces_b=vec3(4.,5.,6.);
uniform vec3 etch_a=vec3(0.);
uniform vec3 etch_b=vec3(0.);
uniform bool fused;
uniform vec3 fused_tone:source_color;
uniform float ink_strength=1.;

void fragment() {
	int f=int(UV2.x+.5);
	int n=int(f<3 ? faces_a[f] : faces_b[f-3]);
	int mark=int(f<3 ? etch_a[f] : etch_b[f-3]);
	float aa=clamp(.65*max(fwidth(UV.x),fwidth(UV.y)),.001,.023);
	vec3 c=print_ink(UV,mark,aa,motion ? TIME : 0.);
	if (fused) c=mix(c,fused_tone,stripe(UV2.y-.348,.017,aa));
	c=pips(c,UV,n,mark,aa);
	float key=dot(NORMAL,vec3(-.43,.57,.72));
	c=mix(c*.72,c,smoothstep(.18,.22,key));
	c=mix(c,PAPER,.41*smoothstep(.92,.97,key));
	c=mix(c,INK,.72*smoothstep(.383,.411,UV2.y));
	c=mix(INK,c,smoothstep(.21,.32,NORMAL.z));
	if (style==4 || style==10 || style==14 || style==25) c=mix(c,inlay,.84*stripe(UV2.y-.392,.011,aa));
	ALBEDO=mix(INK,c,ink_strength);
}
