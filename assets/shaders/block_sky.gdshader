shader_type spatial;
render_mode unshaded;
uniform vec3 horizon : source_color;
uniform vec3 zenith : source_color;
uniform vec3 jewel : source_color;
uniform float time_light = 0.0;
uniform int season = 0;

void fragment() {
	vec2 p = UV + vec2(time_light * .003,0.);
	float dots = 1.0 - smoothstep(.1,.17,length(fract(p*vec2(210.,100.))-.5));
	vec3 sky=mix(zenith,horizon,smoothstep(.15,.83,UV.y));
	ALBEDO=mix(sky,jewel,dots*(season==3 ? .38 : .09));
}
