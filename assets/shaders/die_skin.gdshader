shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx, depth_prepass_alpha;

uniform vec3 faces_a=vec3(1.,2.,3.);
uniform vec3 faces_b=vec3(4.,5.,6.);
uniform vec3 etch_a=vec3(0.);
uniform vec3 etch_b=vec3(0.);
uniform int style;
uniform int contour;
uniform int detail;
uniform bool motion;
uniform bool reflections;
uniform bool fused;
uniform vec3 base_tone:source_color;
uniform vec3 shade_tone:source_color;
uniform vec3 inlay:source_color;
uniform vec3 fused_tone:source_color;
uniform float rim;
uniform float ink_strength=1.;

varying vec3 local;
varying vec3 sight;
varying float side;

void vertex() {
	local=VERTEX;
	sight=vec3(0.,0.,1.) * mat3(MODELVIEW_MATRIX);
	side=UV2.x;
}

float line(float dist,float width,float aa) {
	return 1.-smoothstep(max(0.,width-aa),width+aa,abs(dist));
}

float pip_dist(vec2 p,float n) {
	float d=2.;
	if (n==1. || n==3. || n==5.) d=length(p);
	if (n>=2.) d=min(d,min(length(p-.223),length(p+.223)));
	if (n>=4.) d=min(d,length(abs(p)-.223));
	if (n==6.) d=min(d,length(abs(p)-vec2(.223,0.)));
	return d;
}

float hash(vec2 p) {
	vec3 v=fract(p.xyx*vec3(.1031,.1030,.0973));
	v+=dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}

vec2 spin(vec2 p,float a) {
	return vec2(p.x*cos(a)-p.y*sin(a),p.x*sin(a)+p.y*cos(a));
}

float noise2(vec2 p) {
	vec2 i=floor(p);
	vec2 u=fract(p);
	u=u*u*(3.-2.*u);
	return mix(mix(hash(i),hash(i+vec2(1.,0.)),u.x),mix(hash(i+vec2(0.,1.)),hash(i+1.),u.x),u.y);
}

// Cellular fissures. Distance to the bisector of the closest two cells.
float crack(vec2 p) {
	float first=10.;
	float second=10.;
	vec2 base=floor(p);
	for(int y=-1;y<2;y++) {
		for(int x=-1;x<2;x++) {
			vec2 i=base+vec2(float(x),float(y));
			vec2 r=(i+.18+.64*vec2(hash(i),hash(-i-17.)))-p;
			float k=dot(r,r);
			second=min(second,max(k,first));
			first=min(first,k);
		}
	}
	return sqrt(second)-sqrt(first);
}

float sparkle(vec2 p,float t) {
	float s=hash(floor(p));
	vec2 k=fract(p)-.5;
	return smoothstep(.65,.94,s)*(1.-smoothstep(.0,.24,length(k)))*(.65+.35*cos(t*3.+s*28.));
}

float gear(vec2 point,float aa) {
	float theta=atan(point.y,point.x+.0001);
	float dist=length(point);
	float tooth=smoothstep(.15,.55,sin(theta*12.));
	float ring=line(dist-.082-tooth*.009,.011+tooth*.009,aa);
	float spoke=line(sin(theta*6.)*dist,.005,aa)*step(dist,.07);
	return max(max(ring,spoke),line(dist-.034,.009,aa));
}

float arc_bolt(vec2 p,float t,float aa) {
	float turn=floor(7.*t)*16.;
	float branch=noise2(vec2(p.x*11.+turn,1.))-.5;
	float zig=noise2(vec2(p.x*37.-turn,3.))-.5;
	float a=abs(p.y+.12*branch+.06*zig);
	return line(a,.006,aa)+.38*line(a,.021,aa+.019);
}

vec3 spectrum(float hue) {
	return .58+.4*cos(6.28318*(hue+vec3(0.,.667,.333)));
}

float facets(vec2 p,float shift) {
	vec2 lattice=vec2(p.x+.5*p.y,.866*p.y)*5.;
	float k=step(fract(lattice.x),fract(lattice.y));
	float angle=hash(floor(lattice)+17.*k);
	return .5+.5*cos(angle*15.+shift);
}

void fragment() {
	int f=int(side+.5);
	float n=f<3 ? faces_a[f] : faces_b[f-3];
	int etch=int(.5+(f<3 ? etch_a[f] : etch_b[f-3]));
	vec2 p=UV;
	vec2 q=abs(p);
	float edge=max(q.x,q.y);
	float d=length(p);
	float aa=max(.0014,min(.02,.68*length(fwidth(p))));
	float distance_to_dot=pip_dist(p,n);
	float radius=n==1. ? .148 : .082;
	float stamp=1.-smoothstep(radius-aa,radius+aa,distance_to_dot);
	float groove=distance_to_dot-radius;
	float t=motion ? TIME : 0.;
	vec3 viewdir=normalize(sight);
	vec2 slant=f==0 || f==5 ? viewdir.xz : (f==1 || f==4 ? viewdir.xy : viewdir.zy);
	float diag=dot(p,vec2(.65,.84))+dot(slant,vec2(.32,.44));
	float gloss=line(diag-.225,.057,.085)+.46*line(diag+.38,.028,.052);
	float grain=hash(floor(p*164.));
	float edge_fade=smoothstep(.285,.51,edge);
	vec3 col=mix(base_tone,shade_tone,.09+.48*edge_fade);
	vec3 light=vec3(0.);
	float spec=.13;
	float alpha=1.;
	if(style==0 || style==5) {
		col=mix(base_tone,shade_tone,.046*grain+.21*edge_fade);
		if(style==5)col*=.91+.09*abs(sin(68.*(p.x+.54*p.y)+2.*sin(12.*p.y)));
	}
	if(contour==2 || contour==4) {
		vec3 trim=style==2 || style==13 || style==16 ? inlay : shade_tone;
		col=mix(col,shade_tone,line(edge-rim+.032,.016,aa));
		col=mix(col,trim,line(edge-rim+.032,.008,aa));
		col=mix(col,inlay,line(edge-rim+.012,.006,aa));
	}
	// Contrast is fixed per finish, so a moving glint cannot recolor part of a dot.
	bool pale=style==2 || style==4 || style==10 || style==11 || style==14 || style==17 || style==18 || style==20 || style==21 || style>=23;
	float pulse=.5+.5*sin(t*2.7+side*.79);
	float a=atan(p.y,p.x+.00001);
	float diagonal=p.x-p.y;
	float center_fade=1.-smoothstep(.28,.39,edge);
	float core_glow=0.;
	float cut=0.;
	vec3 glow_color=inlay;
	if (style==1 || style==12) {
		float slick=sin(14.*diag+1.6*sin(13.*p.y+t)+t);
		if(style==12)col=mix(col,vec3(.99,.88,.84)+.14*spectrum(2.*diag+.19*slick),.27+.42*slick);
		if(reflections)col+=.22*line(diag-.29+.06*sin(t),.042,.05);
		spec=.33;
	} else if (style==2 || style==5 || style==13 || style==16) {
		// Engraved borders, corner diamonds, dark channels with bright rims.
		float knot=abs(q.x-.298)+abs(q.y-.298);
		float engraving=line(knot-.066,.009,aa)*center_fade;
		if(style==5) {
			engraving=line(abs(q.x+q.y-.586),.011,aa)*step(edge,.332);
			col=mix(col,shade_tone,.6*engraving);
		} else {
			vec2 corner=vec2(min(q.x,q.y),edge);
			float braid=line(corner.y-.294-.028*cos(40.*corner.x),.007,aa);
			float plate=line(q.x+q.y-.418,.01,aa)*line(edge-.356,.028,aa);
			if(style==13) {
				float veins=noise2(5.*local.xy+local.yz*3.);
				col=mix(col,shade_tone,.55*smoothstep(.36,.79,veins));
				col+=.18*line(veins-.52,.03,.044);
			}
			if(style==2)engraving=max(engraving,.7*line(q.x+q.y-.267,.01,aa));
			if(style==16) {
				col=mix(shade_tone,base_tone,.71+.29*sin(15.*diag+.44*t));
				col=mix(col,shade_tone,.88*line(edge-rim+.032,.016,aa));
				col=mix(col,inlay,line(edge-rim+.022,.006,aa));
				spec=.37;
			}
			col=mix(col,inlay,max(max(plate,engraving),braid*(style==16 ? .89 : .29)));
		}
	} else if(style==3 || style==4 || style==6 || style==8 || style==9 || style==17) {
		spec=.28;
		float grainline=sin(392.*p.y+35.*noise2(vec2(p.x*.31,p.y*39.)));
		col+=.043*grainline;
		if(style==3)col=mix(col,inlay,.73*line(edge-.32,.009,aa));
		if(style==4)col=mix(col,shade_tone,.64*line(abs(q.x-q.y)-.24,.02,aa));
		if(style==6)col=mix(col,inlay,.36*smoothstep(.5,.8,noise2(13.*p)));
		if(style==8)col=mix(col,inlay,.34*line(edge-.33,.008,aa));
		if(style==9) {
			col=mix(col,shade_tone,.5*line(d-.24,.014,aa));
			col+=.19*line(d-.27,.01,aa);
			col+=.24*line(diag-.06-.12*sin(t),.04,.05);
		}
		if(style==17) {
			col=mix(shade_tone,base_tone,smoothstep(-.075,.075,p.x));
			col=mix(col,inlay,line(p.x,.033,aa));
			col=mix(col,shade_tone,line(edge-rim+.032,.012,aa));
		}
		if(style!=9) {
			float stud=length(q-vec2(.309));
			col=mix(col,shade_tone,line(stud,.042,aa));
			col=mix(col,inlay,line(stud,.024,aa));
			col*=1.-.52*line(abs(q.x-q.y),.004,aa)*line(stud,.019,aa);
		}
	} else if(style==7 || style==15 || style==22) {
		vec2 layer=p+slant*.23;
		float k=facets(layer,.08*t+diag*2.);
		float inner=facets(.78*layer+.14*slant,diag+.45*t);
		if(style==7) {
			k=noise2(layer*6.+.05*t);
			inner=noise2(7.*p+10.*k);
		}
		col=mix(shade_tone,base_tone,.22+.48*k+.29*inner);
		col+=inlay*(.27*k*inner+.36*line(edge-.324,.018,aa));
		col+=.42*line(diag-.25+.08*sin(t),.017,aa);
		if(style==22)alpha=.69+.22*k;
		else alpha=.8+.15*k;
		core_glow=sparkle(7.*layer,t);
		spec=.34;
	} else if(style==10 || style==19) {
		float wave=style==10 ? d : length(vec2(abs(p.x)-.24,p.y));
		float band=sin(wave*46.-t*3.);
		col=mix(col,shade_tone,.44+.29*band);
		core_glow=.65*smoothstep(.69,1.,band)+.28*line(edge-.347,.026,aa);
	} else if(style==11) {
		core_glow=arc_bolt(vec2(p.x-diag*.5,diagonal*.42),t,aa);
		core_glow+=.7*arc_bolt(p.yx-vec2(0.,.21),t+1.4,aa);
		col+=.5*inlay*line(edge-.348,.011,aa);
	} else if(style==14) {
		vec2 offset=vec2(.155,.078);

		float teeth=gear(spin(p-offset,.44*t)*.55,aa*.55);
		teeth=max(teeth,gear(spin(p+offset,-.54*t)*.71,aa*.71));
		col=mix(col,inlay,.86*teeth*center_fade);
		col=mix(col,vec3(1.,.98,.67),.86*line(edge-.314,.012,aa));
		col=mix(col,inlay,line(length(q-.294),.04,aa));
	} else if(style==18 || style==23) {
		// Glowing veins on obsidian, or a hot plasma filament.
		if(style==18) {
			float k=sin(p.x*15.+3.*sin(p.y*10.+t)+t*.78);
			col=mix(col,shade_tone,.47+.41*k);
			core_glow=.82*line(k,.05,.22)+.24*pulse;
		} else {
			float v=detail>0 ? crack(4.6*p+side*2.88) : abs(sin(17.*p.x+sin(11.*p.y)));
			float heat=noise2(vec2(7.*p.x,8.*p.y-.56*t));
			core_glow=(.51+.57*heat)*(1.-smoothstep(.011,.059+aa,v));
			col=mix(col,inlay,.56*(1.-smoothstep(.04,.31,v)));
			glow_color=mix(inlay,vec3(1.,.89,.34),heat*.72);
		}
	} else if(style==20) {
		float foil=step(.02,sin(3.*a+.52));
		core_glow=max(max(line(d-.20,.095,aa)*foil,line(d,.058,aa)),line(edge-.346,.012,aa))*(.67+.26*pulse);
		col+=.18*inlay*noise2(p*9.);
	} else if(style==21 || style==24 || style==25) {
		vec2 space=p+slant*.125;
		float range=length(space);
		float phase=atan(space.y,space.x+.00001);
		float stars=sparkle(space*14.+t*.08,t)+.7*sparkle(space*23.+t*.034,t);
		if(style==24) {
			float cloud=noise2(space*4.+.075*t);
			float helix=cos(phase*2.+15.*range+t*.35);
			col=mix(shade_tone,base_tone,.47+.55*cloud+.15*helix);
			col+=.36*inlay*cloud*(.5+.5*helix);
			core_glow=stars;
			glow_color=vec3(.82,.96,1.);
		} else {
			float band=cos(phase*2.-range*41.+t*1.77);
			vec2 plane=spin(space,.39+.1*sin(t));
			float lens=length(plane*vec2(.86,2.7));
			core_glow=(.62+.38*band)*max(line(range-.164,.011,aa+.017),line(lens-.347,.029,aa+.039));
			if(style==21) {
				glow_color=vec3(.73,.65,1.);
				float well=cos(42.*range-t*1.25);
				core_glow=.39*smoothstep(.63,.98,well)+.64*line(lens-.41,.014,aa);
				col+=.14*glow_color*smoothstep(.0,.97,well);
			}
			else {
				core_glow+=.4*line(range-.169,.012,.052);
				col+=vec3(.5,.23,.66)*.37*smoothstep(.3,1.,band);
			}
			core_glow+=stars*step(.23,range);
			if(style==25)col*=smoothstep(.126,.19,range);
		}
	}
	light=glow_color*core_glow;

	if(fused)col=mix(col,fused_tone,line(edge-.41,.026,aa));
	// Each inlay belongs to this physical face. A separate border keeps an
	// engraving recognizable when paired with its matching body finish.
	vec3 tint=vec3(0.);
	float intensity=0.;
	if (etch>0) {
		float bezel=line(edge-.341,.018,aa);
		float pad=1.-smoothstep(.331,.364,edge);
		vec3 painted=vec3(0.);
		vec3 flare=vec3(0.);
		float accent=0.;
		if(etch==1) {
			tint=vec3(1.,.76,.14);
			painted=mix(vec3(.82,.34,.025),tint,.62+.29*cos(diag*17.+t*.84));
			accent=.8*line(q.x+q.y-.424,.01,aa)+.5*line(d-.24,.007,aa);
			flare=vec3(1.,.94,.5);
		} else if(etch==2) {
			tint=vec3(1.,.33,.038);
			float flame=noise2(vec2(p.x*10.,p.y*4.+t*.9));
			painted=mix(vec3(.26,.044,.033),tint,flame*.69);
			accent=.73*line(groove,.035,.057)+.54*smoothstep(.55,.95,flame);
			flare=vec3(1.,.29,.063);
		} else if(etch==3) {
			tint=vec3(.69,.94,1.);
			painted=mix(vec3(.19,.42,.55),vec3(.84,.9,.98),.5+.45*sin(diag*10.+2.*slant.y));
			painted+=vec3(.17)*line(diag+.17,.072,.036);
			flare=vec3(.86,.95,1.);
			accent=reflections ? .43*line(diag-.105-.06*sin(t),.037,.018)+.66*line(diag-.196,.007,aa) : 0.;
		} else if(etch==4) {
			tint=vec3(.46,.93,1.);
			float splinter=facets(p+slant*.047,.6*t);
			painted=mix(vec3(.11,.5,.75),tint,.24+.63*splinter);
			accent=smoothstep(.24,.37,edge)*(.28+.53*noise2(p*21.));
			accent+=.42*line(sin(a*3.)*d,.007,aa);
			flare=vec3(.84,.99,1.);
		} else if(etch==5 || etch==10) {
			vec3 prism=spectrum(diag*.78+t*.13);
			tint=etch==5 ? vec3(1.,.83,.56) : prism;
			if(etch==5) {
				painted=mix(vec3(.2,.07,.29),vec3(.45,.09,.43),pulse);
				accent=line(q.x+q.y-.278,.012,aa)*.73;
				accent+=step(.21,edge)*line(edge+min(q.x,q.y)*.45-.29,.007,aa);
			} else {
				painted=prism;
				accent=.26*line(sin(diag*16.+t),.51,.19);
			}
			flare=tint;
		} else if(etch==6) {
			tint=vec3(.68,1.,.95);
			painted=mix(vec3(.13,.41,.42),tint,.74+.16*facets(p,diag+t*.2));
			alpha=mix(alpha,.54+.21*gloss,pad);
			flare=vec3(.68,.94,1.);
			float fracture=abs(p.y+p.x*.87+.064*abs(fract(p.x*6.)-.5));
			accent=.63*line(fracture,.007,aa)+.47*line(diag-.164,.017,aa);
		} else if(etch==7) {
			tint=vec3(1.,.086,.16);
			painted=vec3(.22,.015,.075);
			float vein=detail>0 ? crack(4.*p+7.) : abs(sin(16.*p.y+sin(11.*p.x)));
			accent=(.42+.4*pulse)*line(vein,.029,aa+.033);
			flare=tint;
		} else if(etch==8) {
			tint=vec3(.52,1.,.49);
			painted=vec3(.039,.34,.254);
			float leaf_radius=abs(sin(a*3.+t*.09))*.2+.083;
			accent=.58*line(d-leaf_radius,.009,aa)+.25*line(d-leaf_radius*.71,.007,aa);
			flare=tint;
		} else if(etch==9) {
			tint=vec3(.55,.6,.77);
			painted=vec3(.017,.018,.052);
			accent=(.32+.15*pulse)*line(edge-.29,.006,aa);
			flare=tint;
		} else {
			tint=vec3(.85,.39,1.);
			painted=vec3(.16,.04,.23);
			float runes=abs(fract((a+PI)*12./TAU)-.5);
			accent=.72*line(d-.232,.008,aa)*step(.1,runes);
			accent+=.69*line(d-.32+.15*runes,.009,aa);
			flare=tint;
		}
		pale=etch==2 || etch==5 || (etch>=7 && etch!=10);
		col=mix(col,painted,.94*pad);
		col=mix(col,vec3(.033,.07,.09),line(edge-.34,.034,aa));
		col=mix(col,tint,bezel);
		intensity=.39*pad;
		light=mix(light,flare*accent,pad)+tint*.35*bezel;
		spec*=1.-.7*pad;
	}

	if(reflections)col+=spec*gloss;
	float dark=pale ? 1. : 0.;
	vec3 ink=mix(vec3(.019,.046,.054),vec3(1.,.959,.799),dark);
	if(n==1.)ink=mix(vec3(.832,.076,.035),vec3(1.,.75,.363),dark);
	if(etch>0 && pale)ink=mix(ink,tint,.31);
	if(etch==2)ink=mix(vec3(1.,.68,.04),vec3(1.,1.,.72),pulse);
	if(etch==1)ink=vec3(.23,.067,.028);
	if(etch==9)ink=vec3(.22,.27,.39);
	vec3 border=mix(vec3(1.,.976,.921),vec3(.025,.056,.084),dark);
	float ring=line(groove,.016,aa);
	if(etch==1 || etch==2 || etch==9)border=tint;
	vec2 grad=normalize(vec2(dFdx(distance_to_dot),dFdy(distance_to_dot))+.0000001);
	float relief=line(groove,.012,.022);
	NORMAL=normalize(NORMAL+vec3(grad*relief*.46,0.));
	col=mix(col,border,ring*.75);
	col=mix(col,ink,stamp);
	light*=1.-max(stamp,ring);
	float gleam=line(groove+.012,.012,aa);
	col*=1.-.19*gleam;
	ALBEDO=col*ink_strength;
	EMISSION=(light+(pale ? .27 : .0)*stamp*ink+intensity*ring*border)*ink_strength;
	ROUGHNESS=.57;
	SPECULAR=reflections ? .17 : .0;
	ALPHA=mix(alpha,1.,max(stamp,ring));
}
