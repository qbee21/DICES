shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform vec3 tint : source_color = vec3(.078,.073,.093);
uniform float strength=.8;
void fragment() {
	vec2 p=abs(UV*2.-1.);
	float dist=length(max(p-vec2(.28),vec2(0.)));
	ALBEDO=tint;
	ALPHA=strength*(1.-.78*smoothstep(.265,.294,dist)-.22*smoothstep(.225,.52,dist));
}
