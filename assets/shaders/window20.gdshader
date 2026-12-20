shader_type spatial;
render_mode unshaded;

// The rose and the tall panes share one world-space pattern. The lead lines
// follow the actual window frames, even when the camera travels past them.
uniform vec3 horizon : source_color;
uniform vec3 zenith : source_color;
uniform vec3 jewel : source_color;
uniform float time_light = 0.0;
uniform int season = 0;
varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;
}

float seed2(vec2 p) {
	return fract(sin(dot(p, vec2(23.41, 65.39))) * 1757.22);
}

float lead(float d, float thickness) {
	float px = max(.001, fwidth(d)*.7);
	return 1. - smoothstep(thickness-px, thickness+px, abs(d));
}

void fragment() {
	vec2 p = vec2(abs(world.x),world.y);
	bool rose = p.x < 4.;
	vec2 q = vec2((p.x-5.72)/3.26, (p.y-3.7)/3.06);
	vec2 local = fract(q)-.5;
	vec2 ray = (world.xy-vec2(0.,6.45))/3.4;
	float r = length(ray);
	float a = atan(ray.y,ray.x);
	float diamond = abs(local.x)+abs(local.y);
	float line = lead(diamond-.46,.008) + lead(diamond-.39,.006);
	float flare = lead(diamond-.22,.013);
	float shade = .08*seed2(floor(q*vec2(4.,2.)));
	float glow = .5+.5*cos(p.x*1.6+p.y*.85-time_light*.7);
	vec3 sky = mix(horizon,zenith,smoothstep(.35,8.9,p.y));
	sky *= .75+shade+.18*glow;
	if (rose) {
		float petals = abs(cos(a*float(8+season*4)));
		line = lead(r-.915,.009)+lead(r-.84+.13*petals,.009);
		flare = lead(r-.91,.014)+lead(r-.81+.18*petals,.016);
		sky=mix(horizon,zenith,.14+.67*petals);
		sky+=jewel*(.14+.24*glow)*smoothstep(.59,.87,r);
	} else {
		float f = smoothstep(.34,.38,diamond)-smoothstep(.42,.46,diamond);
		sky=mix(sky,jewel,.42*f);
		if (season==0) {
			sky+=jewel*.32*lead(diamond-.12,.04);
		} else if (season==1) {
			float hour = length(local);
			float dial = atan(local.y,local.x);
			line+=lead(hour-.30,.008);
			flare+=lead(hour-.265,.016)*smoothstep(.4,.8,cos(12.*dial));
			flare+=lead(local.x*sin(time_light*.18)-local.y*cos(time_light*.18),.013)*(1.-smoothstep(.17,.21,hour));
		} else if (season==2) {
			vec2 w = q*vec2(4.,2.);
			float arc=length(fract(w)-vec2(.5,.0));
			flare+=lead(arc-.46,.026);
			sky+=horizon*.22*sin(time_light*.53+p.y*1.6);
		} else {
			vec2 star = q*vec2(7.,8.);
			float spark = seed2(floor(star));
			vec2 gap=abs(fract(star)-.5);
			flare+=step(.71,spark)*lead(gap.x*gap.y+.09*length(gap),.023)
				*(.5+.5*cos(time_light*1.7+spark*46.));
		}
	}
	sky=mix(sky,jewel,clamp(flare,0.,1.)*.88);
	ALBEDO=mix(sky,zenith*.35,clamp(line,0.,1.)*.82);
}
