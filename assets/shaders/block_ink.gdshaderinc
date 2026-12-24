// Same screen print in the tray, inspector and flat mode. All coordinates
// measure one die width from -0.5 to 0.5, independent of resolution.
uniform int style;
uniform int detail;
uniform bool motion;
uniform bool reflections;
uniform vec3 base_tone:source_color;
uniform vec3 shade_tone:source_color;
uniform vec3 inlay:source_color;

const vec3 INK=vec3(.078,.073,.093);
const vec3 PAPER=vec3(1.,.959,.855);
const vec3 RED=vec3(.86,.162,.126);
const vec3 LABELS[11]=vec3[](
	vec3(1.,.71,.13), vec3(.99,.31,.14), vec3(.39,.76,.98),
	vec3(.73,.81,.82), vec3(.72,.49,.93), vec3(.68,.92,.89),
	vec3(.97,.31,.29), vec3(.47,.81,.41), vec3(.69,.66,.59),
	vec3(.82,.55,.92), vec3(.65,.62,.56)
);

float stripe(float d,float w,float aa) {
	return 1.-smoothstep(w-aa,w+aa,abs(d));
}

float dots(vec2 p,float r,float aa){
	return stripe(length(fract(p)-.5),r,aa);
}

vec3 print_ink(vec2 p,int mark,float aa,float t) {
	float x=p.x, y=p.y;
	float u=x+.46*y;
	float v=y-.22*x;
	float e=max(abs(x),abs(y));
	vec3 c=base_tone;
	if (detail>0) {
		if (style==1 || style==4) {
			// A bright edge and a double reflection on tinted plastic.
			c=mix(c,shade_tone,smoothstep(.22,.41,e)*.6);
			c=mix(c,inlay,.7*stripe(e-.393,.018,aa));
		} else if (style==2) {
			float z=u+abs(v+.05)*1.6;
			c=mix(c,shade_tone,stripe(z-.27,.153,aa));
			c=mix(c,inlay,max(stripe(z-.27,.10,aa),stripe(z-.53,.024,aa)));
			c=mix(c,PAPER,stripe(u+.26,.028,aa));
		} else if (style==3 || style==6 || style==8 || style==9 || style==16 || style==22) {
			// Screen-printed metal with a dark horizon and two hard rim lights.
			float horizon=y+x*.36;
			c=mix(c,shade_tone,.78*stripe(horizon-.126,.07,aa));
			c=mix(c,inlay,.97*max(stripe(horizon+.125,.075,aa),stripe(horizon+.26,.022,aa)));
			if (style==8) c=mix(c,shade_tone,.72*stripe(abs(x)-abs(y),.017,aa));
			if (style==22) c=mix(c,inlay,.82*step(.33,e+.076*sin(u*39.)));
			if (style==16) c=mix(c,inlay,.93*stripe(e-.34,.017,aa));
		} else if (style==5) {
			c=mix(c,shade_tone,.8*smoothstep(.31,.43,e+.06*sin(u*31.)+.02*sin(v*110.)));
			c=mix(c,shade_tone,.5*stripe(v+.32,.009,aa)*step(.15,x));
		} else if (style==7) {
			float seam=min(abs(y),min(abs(x),abs(abs(x)-.302+.88*y*y)));
			c=mix(c,shade_tone,stripe(seam,.021,aa));
		} else if (style==10) {
			c=mix(c,inlay,stripe(y+.31,.024,aa));
			c=mix(c,inlay,step(fract(x*9.),.65)*step(.135,y)*step(y,.26+.068*sin(floor(x*9.)*3.+t*4.)));
		} else if (style==11) {
			float bolt=u+.105*sign(y);
			c=mix(c,inlay,stripe(bolt,.16-.28*abs(y),aa));
			c=mix(c,inlay,step(.338,abs(y))*step(.46,fract(u*6.)));
		} else if (style==12) {
			c=mix(c,shade_tone,stripe(u+.288,.146,aa));
			c=mix(c,inlay,stripe(v-.228,.125,aa));
			c=mix(c,PAPER,stripe(v-.228,.024,aa));
		} else if (style==13) {
			c=mix(c,shade_tone,stripe(e-.344,.019,aa));
			c=mix(c,inlay,stripe(length(p*vec2(.82,1.)),.295,aa));
			c=mix(c,shade_tone,.67*max(stripe(x,.018,aa),stripe(x-.109*sin(y*17.),.036,aa)*step(abs(y),.178)));
		} else if (style==14) {
			c=mix(c,inlay,.53*step(.51,fract(v*3.)));
			c=mix(c,shade_tone,.86*stripe(fract(v*3.)-.5,.041,aa*3.));
		} else if (style==15) {
			c=mix(c,shade_tone,stripe(y,.145,aa));
			c=mix(c,inlay,max(stripe(y+.22,.031,aa),stripe(y-.22,.031,aa)));
			c=mix(c,PAPER,stripe(y,.04,aa)*step(abs(x),.31));
		} else if (style==17) {
			c=mix(c,shade_tone,step(0.,u));
			c=mix(c,inlay,stripe(u,.048,aa));
		} else if (style==18 || style==20) {
			c=mix(c,shade_tone,.91*stripe(v-.057*sin(x*9.),.145,aa));
			c=mix(c,inlay,.91*stripe(v-.057*sin(x*9.)-.18,.039,aa));
			c=mix(c,PAPER,.57*dots(vec2(5.*x,4.*y+t*.54),.133,aa*4.));
		} else if (style==19) {
			c=mix(c,inlay,.67*stripe(fract((x+abs(y))*5.-t*.62)-.5,.117,aa*5.));
		} else if (style==21) {
			float grain=v*6.+.22*sin(8.*x+v)+.09*sin(17.*x+v*5.);
			c=mix(c,shade_tone,.73*stripe(fract(grain)-.5,.092,aa*6.));
			c=mix(c,inlay,.79*stripe(fract(grain)-.33,.038,aa*6.));
		} else if (style==23) {
			float fire=y+.14*sin(x*24.+y*4.+t*3.)+.085*sin(x*19.-t*2.);
			c=mix(shade_tone,c,step(-.183,fire));
			c=mix(c,inlay,step(.041,fire));
		} else if (style==24) {
			float block=floor(x*8.);
			c=mix(c,shade_tone,step(.12+.131*sin(block*51.),y));
			c=mix(c,inlay,step(.29,y)*step(.61,fract(x*16.))*step(.41,fract(y*15.)));
		} else if (style==25) {
			c=mix(c,inlay,max(stripe(e-.358,.015,aa),stripe(e-.307,.008,aa)));
			c=mix(c,inlay,.36*stripe(fract(u*6.)-.5,.055,aa*6.));
		}
		if (detail==2) c=mix(c,INK,.21*dots(vec2(u,v)*16.,.23,aa*16.)*smoothstep(.05,.4,v+.32*x));
		if (reflections) {
			float glint=u+.37-.112*sin(t*1.72);
			c=mix(c,PAPER,.49*max(stripe(glint,.038,aa),stripe(glint+.09,.012,aa))*step(y,-.115));
		}
	}
	// Adhesive labels belong to physical sides, even on duplicate numbers.
	if (mark>0) {
		float cut=max(abs(x-.08*y),abs(y+.08*x));
		vec3 sticker=LABELS[clamp(mark-1,0,10)];
		if (mark==10) sticker=mix(sticker,vec3(.39,.89,.73),step(0.,u));
		if (mark==11) sticker=mix(sticker,INK,stripe(x-.079*sin(15.*y)-.44*y,.013,aa));
		c=mix(c,INK,stripe(cut,.359,aa));
		c=mix(c,PAPER,stripe(cut,.34,aa));
		c=mix(c,sticker,stripe(cut,.314,aa));
	}
	return c;
}

vec3 pips(vec3 c,vec2 p,int n,int mark,float aa) {
	float d=2.;
	if (n==1 || n==3 || n==5) d=length(p);
	if (n>=2) d=min(d,min(length(p-.223),length(p+.223)));
	if (n>=4) d=min(d,length(abs(p)-.223));
	if (n==6) d=min(d,length(abs(p)-vec2(.223,0.)));
	bool light=mark==0 && (style==1 || style==2 || style==4 || style==10 || style==11 || style==14 || style==15 || style==17 || style==19 || style==23 || style==24 || style==25);
	vec3 dot_color=light ? PAPER : (n==1 && style==0 && mark==0 ? RED : INK);
	float r=n==1 ? .149 : .083;
	c=mix(c,light ? INK : PAPER,stripe(d,r+.014,aa));
	return mix(c,dot_color,stripe(d,r,aa));
}
