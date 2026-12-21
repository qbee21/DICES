extends RefCounted

# Everything lives on the backdrop, below the HUD. Coordinates are in the
# original paintings' pixel space. No full-screen buffer or gameplay RNG.
const SIZE=Vector2(1672,941)
const FIRES={
	"moon22":[Vector2(88,135),Vector2(1572,132)],
	"felt22":[Vector2(60,124),Vector2(1623,124)],
	"treasury22":[Vector2(88,159),Vector2(1582,159)],
	"shop22":[Vector2(431,144),Vector2(1247,144)],
	"forge22":[Vector2(104,544),Vector2(1624,161)],
	"menu22":[Vector2(725,328),Vector2(1609,266)],
}
const GLEAMS={
	"moon22":[Vector2(830,323),Vector2(850,381),Vector2(1436,320)],
	"felt22":[Vector2(95,226),Vector2(1570,225),Vector2(833,160)],
	"treasury22":[Vector2(620,279),Vector2(821,216),Vector2(958,286),Vector2(790,266)],
	"shop22":[Vector2(349,192),Vector2(1197,316),Vector2(798,300),Vector2(1299,275)],
	"forge22":[Vector2(93,792),Vector2(420,677),Vector2(600,284)],
	"menu22":[Vector2(1478,589),Vector2(1248,104),Vector2(723,749),Vector2(1288,527),Vector2(1004,278)],
}
const REACTION={"open":"treasury22","buy":"shop22","smith":"forge22"}

static func attach(plate:TextureRect,prefs:Dictionary)->void:
	if prefs.reduced or prefs.speed==2 or not plate.texture:return
	var scene:=plate.texture.resource_path.get_file().get_basename()
	if scene not in FIRES or plate.has_node("Ambience23"):return
	if not prefs.particles and not prefs.flash and scene in ["felt22","moon22"]:return
	var art:=SceneLight.new()
	art.name="Ambience23"
	art.scale=plate.size/SIZE
	art.room=scene
	art.paint=plate.texture
	art.motes=prefs.particles
	art.lights=prefs.flash
	art.rate=[1.,1.7,0.,.72][prefs.speed]
	plate.add_child(art)

static func react(plate:TextureRect,kind:String)->void:
	if not is_instance_valid(plate):return
	var art:=plate.get_node_or_null("Ambience23") as SceneLight
	if art and REACTION.get(kind,"")==art.room:
		art.beat=0.
		art.queue_redraw()

class SceneLight extends Node2D:
	const GOLD=Color("ffba4b")
	const ICE=Color("90cbff")
	const FIRE=Color("ff7321")
	const PEARL=Color("fff3b7")
	var paint:Texture2D
	var room:String
	var lights:bool
	var motes:bool
	var rate:float
	var beat:=1.
	var time:=0.
	var elapsed:=0.
	var falloff:GradientTexture2D
	var cutouts:Array[ArrayMesh]=[]

	func _ready()->void:
		# The UI rebuilds on selections. Maintain the phase of ambient loops.
		time=Time.get_ticks_msec()*.001
		falloff=GradientTexture2D.new()
		falloff.width=96
		falloff.height=96
		falloff.fill=GradientTexture2D.FILL_RADIAL
		falloff.fill_from=Vector2(.5,.5)
		falloff.fill_to=Vector2(1.,.5)
		var colors:=Gradient.new()
		colors.offsets=PackedFloat32Array([0.,.3,.62,1.])
		colors.colors=PackedColorArray([Color.WHITE,Color(Color.WHITE,.54),Color(Color.WHITE,.14),Color(Color.WHITE,0.)])
		falloff.gradient=colors
		if room=="menu22":
			cutouts=[cutout(Vector2(883,295),Vector2(82,85)),
				cutout(Vector2(1401,355),Vector2(110,120)),
				cutout(Vector2(1068,491),Vector2(167,167))]

	func _process(delta:float)->void:
		elapsed+=delta
		if elapsed<1./36. and beat>=1.:return
		time+=elapsed
		beat=minf(1.,beat+elapsed*rate/.64)
		elapsed=0.
		queue_redraw()

	func glow(p:Vector2,r:float,c:Color,a:float)->void:
		if lights:draw_texture_rect(falloff,Rect2(p-Vector2.ONE*r,Vector2.ONE*r*2.),false,Color(c,a))

	func star(p:Vector2,r:float,c:Color)->void:
		if r<.6:return
		var v:=PackedVector2Array()
		for i in 8:v.append(p+Vector2.from_angle(i*PI/4.)*r*(.27 if i%2 else 1.))
		draw_colored_polygon(v,c)

	func _draw()->void:
		if lights:
			for point:Vector2 in FIRES[room]:
				var phase:=point.x+time*8.
				var strength:=.18+.06*sin(phase)+.04*sin(phase*1.737)+.02*sin(phase*3.1)
				var radius:=182. if point.y>500 else 102.
				glow(point,radius,FIRE,strength)
				glow(point+Vector2(2.*sin(phase),-9.*cos(phase)),radius*.55,PEARL,strength)
			for point:Vector2 in GLEAMS[room]:
				var shine:=pow(maxf(0.,cos(time*1.84+point.x)),14.)
				if shine>.01:
					glow(point,46.,GOLD,shine*.57)
					star(point,16.*shine,Color(PEARL,shine))
		if motes:window_dust()
		match room:
			"menu22":floating_dice()
			"shop22":merchant()
			"forge22":smith()
			"treasury22":treasure()

	func window_dust()->void:
		var menu:=room=="menu22"
		var origin:=Vector2(1510 if menu else 1230,0.)
		var depth:=420. if menu else (145. if room=="felt22" else 260.)
		var lean:=Vector2(-.83,1.)*depth
		if lights:
			for i in 3:
				var p:=origin+Vector2(50*i+8.*sin(time*.61+i),0)
				var end:=p+lean
				var side:=Vector2.RIGHT*(14.+7.*cos(time*.75+i*5))
				var clear:=Color(ICE,0)
				var blue:=Color(ICE,.08)
				draw_polygon(PackedVector2Array([p-side,p,p+side,end+side*2.,end,end-side*2.]),PackedColorArray([clear,blue,clear,clear,clear,clear]))
		for i in 26:
			var age:=fposmod(time*(.07+.014*(i%4))+i*.618,1.)
			var p:=origin+lean*age+Vector2(sin(i*42.)*120.+sin(i+time*.6)*20.,0.)
			draw_circle(p,1.+.45*(i%4),Color(ICE,.69*sin(age*PI)),true,-1,true)

	# Rigid cutouts move a few pixels. A transparent skirt blends the edges
	# into the painted background while preserving straight faces and pips.
	func cutout(center:Vector2,half_size:Vector2)->ArrayMesh:
		var positions:=PackedVector2Array([center])
		var colors:=PackedColorArray([Color.WHITE])
		var indices:=PackedInt32Array()
		for i in 24:
			var dir:=Vector2.from_angle(i*TAU/24.)
			positions.append(center+dir*half_size)
			positions.append(center+dir*(half_size+Vector2.ONE*22.))
			colors.append(Color.WHITE)
			colors.append(Color(Color.WHITE,0.))
			var a:=2*i+1
			var b:=(a+1)%48+1
			indices.append_array(PackedInt32Array([0,a,b,a,a+1,b,b,a+1,b+1]))
		var uv:=PackedVector2Array()
		for p in positions:uv.append(p/SIZE)
		var data:=[]
		data.resize(Mesh.ARRAY_MAX)
		data[Mesh.ARRAY_VERTEX]=positions
		data[Mesh.ARRAY_COLOR]=colors
		data[Mesh.ARRAY_INDEX]=indices
		data[Mesh.ARRAY_TEX_UV]=uv
		var mesh:=ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
		return mesh

	func floating_dice()->void:
		for i in 3:
			var phase:float=time*[1.72,1.97,1.43][i]+2.*i
			var bob:=Vector2(1.7*cos(phase*.75),sin(phase)*5.)
			draw_mesh(cutouts[i],paint,Transform2D(0.,bob))

	func merchant()->void:
		var delight:=sin(beat*PI)
		var blink:=1.-smoothstep(.0,.09,absf(fposmod(time,4.2)-1.))
		for eye in [Vector2(738,236),Vector2(790,231)]:
			draw_set_transform(eye,-.13)
			draw_circle(Vector2.ZERO,14.,Color("100905"),true,-1,true)
			if delight>.24:
				draw_arc(Vector2(0,4),8.,PI+.16,TAU-.16,14,PEARL,4.5,true)
			else:
				var gaze:=sin(time*1.52)*2.1
				draw_set_transform(eye+Vector2(gaze,0),-.13,Vector2(.72,1.-.86*blink))
				draw_circle(Vector2.ZERO,11.,GOLD,true,-1,true)
				draw_circle(Vector2.ZERO,9.,PEARL,true,-1,true)
			draw_set_transform(Vector2.ZERO)
			glow(eye,21.,GOLD,.2)
		if beat<1.:
			for sign_x in [-1,1]:
				var p:=Vector2(753+sign_x*(129+42*beat),185.-47.*beat)
				glow(p,35.,GOLD,delight*.52)
				star(p,18.*delight,PEARL)
				star(p+Vector2(16*sign_x,23),9.*delight,GOLD)

	func smith()->void:
		var origin:=Vector2(362,640)
		glow(origin,128.,FIRE,.3+.11*sin(time*6.))
		if beat<1.:glow(origin,256.,PEARL,.67*pow(1.-beat,3.))
		if not motes:return
		for i in (38 if beat<1. else 14):
			var burst:=i>=14
			var u:=beat if burst else fposmod(time*.57+i*.618,1.)
			var velocity:=Vector2(sin(i*24.)*242.,-327.+126.*cos(i*13.))
			var p:=origin+velocity*u
			if burst:p.y+=245.*u*u
			else:p.x+=26.*sin(time*2.2+i)
			var hot:=1.-u if burst else sin(u*PI)
			glow(p,11.,FIRE,hot*.7)
			draw_line(p,p+velocity*(.035 if burst else .017),Color(PEARL,hot),2.,true)

	func treasure()->void:
		var center:=Vector2(819,236)
		if beat>=1.:
			glow(center,98.,PEARL,.16+.08*sin(time*2.))
			return
		var open:=smoothstep(.03,.61,beat)
		# Project a wooden lid around the rear hinge. The brass front edge
		# arcs back to meet the painted rim as the interior catches light.
		var front:=Vector2(688+31.*open,245.-83.*sin(open*PI*.5))
		var across:=Vector2(218,-3)
		var alpha:=1.-smoothstep(.25,.57,beat)
		if alpha>.01:
			glow(Vector2(835,177),185.,Color("271346"),.91*alpha)
			var radius:=54.*(1.-open)
			var prev:=front
			var source:=Rect2(821.,264.,53.,34.)
			var curve:=PackedVector2Array([front])
			for i in range(1,9):
				var angle:=i*PI/16.
				var p:=front+Vector2((1.-cos(angle))*32.,-sin(angle)*radius)
				var tint:=Color.WHITE.darkened(.23*cos(angle))
				var edge:=source.position+Vector2(0,source.size.y*(1.-i/8.))
				var uv_x:=Vector2(source.size.x,0)
				var uv_y:=Vector2(0,source.size.y/8.)
				draw_colored_polygon(PackedVector2Array([prev,prev+across,p+across,p]),Color(tint,alpha),
					PackedVector2Array([(edge+uv_y)/SIZE,(edge+uv_x+uv_y)/SIZE,(edge+uv_x)/SIZE,edge/SIZE]),paint)
				curve.append(p)
				prev=p
			for offset in [0.,.11,.88,1.]:
				draw_set_transform(across*float(offset))
				draw_polyline(curve,Color(Color("7f3b12"),alpha),17.,true)
				draw_polyline(curve,Color(GOLD,alpha),13.,true)
				draw_polyline(curve,Color(PEARL,alpha),4.,true)
			draw_set_transform(Vector2.ZERO)
			draw_line(front,front+across,Color(Color("763516"),alpha),16.,true)
			draw_line(front,front+across,Color(GOLD,alpha),12.,true)
			draw_line(front,front+across,Color(PEARL,alpha),3.,true)
			star(front+across*.5,17.,Color(PEARL,alpha))
		var shine:=sin(PI*beat)
		glow(center,186.,PEARL,.66*shine)
		if motes:
			for i in 13:
				var p:=center+Vector2((i-6)*37.,-114.+sin(i*14.)*52.)*beat
				star(p,shine*(7.+i%5),PEARL)
