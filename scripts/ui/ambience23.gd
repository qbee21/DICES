extends RefCounted

const SIZE=Vector2(1920,1080)
const ROOMS=["menu","court","shop"]
const REACTION={"open":"shop","buy":"shop","smith":"shop"}

static func attach(plate:TextureRect,prefs:Dictionary)->void:
	if prefs.reduced or prefs.speed==2 or not plate.texture:return
	var scene:=plate.texture.resource_path.get_file().get_basename()
	if scene not in ROOMS or plate.has_node("Ambience23"):return
	if not prefs.particles and not prefs.flash and scene=="court":return
	var art:=SceneLight.new()
	art.name="Ambience23"
	art.room=scene
	art.finale=plate.get_meta("page","")=="victory"
	art.motes=prefs.particles
	art.lights=prefs.flash
	art.rate=[1.,1.7,0.,.72][prefs.speed]
	art.scale=plate.size/SIZE
	plate.add_child(art)

static func react(plate:TextureRect,kind:String)->void:
	if not is_instance_valid(plate):return
	var art:=plate.get_node_or_null("Ambience23") as SceneLight
	if art and REACTION.get(kind,"")==art.room:
		art.beat=0.
		art.queue_redraw()

class SceneLight extends Node2D:
	var room:String
	var finale:=false
	var lights:bool
	var motes:bool
	var rate:float
	var beat:=1.
	var time:=0.
	var step:=0.

	func _process(delta:float)->void:
		time+=delta
		step+=delta
		beat=minf(1.,beat+delta*rate*3.4)
		if step<.033:return
		step=0.
		queue_redraw()

	func _draw()->void:
		if motes:
			for i in 28:
				var p:=Vector2(fposmod(i*113.+time*9.,1920.),fposmod(i*197.-time*12.,1080.))
				if room=="court" and p.x>260 and p.x<1660:continue
				draw_circle(p,1.+i%3,Color("ffcf66",.24+.19*sin(i+time)))
		if finale and motes:
			for i in 48:
				var p:=Vector2(fposmod(i*193.,1920.)+sin(i+time*3.)*32.,fposmod(time*(142.+i)+i*167.,1080.))
				var tone:Color=[Color("f8b62d"),Color("f26335"),Color("52b788"),Color("459bd8")][i%4]
				draw_line(p,p+Vector2.from_angle(time*3.+i)*18,tone,8,true)
		if room=="menu" and not finale:
			# Bass pulse at the boombox. Drawn beneath every menu control.
			for i in 3:
				var t:=fposmod(time*.8+i*.24,1.)
				draw_arc(Vector2(1824,779),34+78*t,3.8,5.9,18,Color("ffca4c",.74*(1.-t)),5,true)
			if lights:
				var f:=maxf(0.,sin(time*2.9))
				var p:=Vector2(1616,511)
				draw_line(p-Vector2(17,0)*f,p+Vector2(17,0)*f,Color(Color.WHITE,f),3,true)
				draw_line(p-Vector2(0,24)*f,p+Vector2(0,24)*f,Color(Color.WHITE,f),3,true)
		if room=="shop" and beat<1.:
			for i in 19:
				var direction:=Vector2.from_angle(TAU*i/19.)
				draw_line(Vector2(960,224)+direction*(96+72*beat),Vector2(960,224)+direction*(129+92*beat),Color("ffce56",1.-beat),6,true)
