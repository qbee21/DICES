extends Node2D
## A short-lived drawing on the current room, never an input or timing gate.
const Sheet=preload("res://scripts/ui/route_sheet.gd")
const RouteArt=preload("res://assets/textures/route22.png")
const DICE=[preload("res://assets/icons/d2.svg"),preload("res://assets/icons/d1.svg"),preload("res://assets/icons/d5.svg")]
const TIMES={"boss":.56,"reward":.49,"defeat":.60,"smith":.39,"buy":.34}
const INK=Color("120a2c")
const GOLD=Color("ffce64")
const CREAM=Color("fff1b7")
const WALLET=Vector2(1621,73)
const CENTER=Vector2(960,510)
const FULL=Rect2(0,0,1920,1080)

var kind:String
var texture:Texture2D
var origin:Vector2
var target:Vector2
var particles:bool
var flash:bool
var duration:float
var phase:=0.

static func play(ui,action:String,data:Dictionary={})->void:
	if action not in TIMES or ui.prefs.reduced or ui.prefs.speed==2:return
	var effect:=new()
	effect.kind=action
	effect.duration=TIMES[action]*[1.,.55,0.,1.5][ui.prefs.speed]
	effect.particles=ui.prefs.particles
	effect.flash=ui.prefs.flash
	effect.z_index=38
	effect.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	match action:
		"boss":
			var art:String=ui.s.route.art
			var slot:=Sheet.IDS.find(art)
			effect.texture=ui.sheet_icon(RouteArt,Sheet.cell(slot),Sheet.SIDE) if slot>=0 else ui.icon_texture(art)
			effect.target=ui.Hall.spot22(0,false,true)
		"buy":
			var icon:String=data.get("icon","")
			var dest=ui.item_nodes.get(icon)
			if not icon or (not data.has("end") and not is_instance_valid(dest)):
				effect.free()
				return
			effect.texture=ui.icon_texture(icon)
			effect.origin=data.get("start",Vector2(396,317))
			effect.target=data.end if data.has("end") else dest.get_rect().get_center()
		"smith":
			effect.target=Vector2(344,430) if ui.s.get("event",{}).get("done",false) else Vector2(405,740)
	ui.layer.add_child(effect)

func _input(event:InputEvent)->void:
	if event.is_pressed() and not event.is_echo():
		hide()
		queue_free()

func _process(delta:float)->void:
	phase+=delta/duration
	if phase>=1.:
		queue_free()
	else:
		queue_redraw()

func _draw()->void:
	match kind:
		"boss":entrance()
		"reward":payout()
		"defeat":fracture()
		"smith":hammer()
		"buy":collect()

func halo(at:Vector2,radius:float,tone:Color,intensity:float)->void:
	for i in range(16,0,-1):
		var fraction:=i/16.
		draw_circle(at,radius*fraction,Color(tone,intensity*(1.-fraction)*.082))

func glint(at:Vector2,r:float)->void:
	if not flash or r<=0.:return
	draw_line(at-Vector2(0,r),at+Vector2(0,r),CREAM,2.,true)
	draw_line(at-Vector2(r*.74,0),at+Vector2(r*.74,0),CREAM,2.,true)
	draw_circle(at,r*.23,Color.WHITE)

func entrance()->void:
	var appear:=smoothstep(0.,.24,phase)
	var settle:=smoothstep(.57,1.,phase)
	var reveal:=smoothstep(.30,.65,phase)
	var focus:=appear*(1.-settle)
	draw_rect(FULL,Color(INK,.84*focus))
	var center:=CENTER.lerp(target,settle)+Vector2(0,45.*(1.-appear))
	var size:=lerpf(290.+112.*appear,214.,settle)
	halo(center,size*.86,Color("c486ff"),focus)
	var trim:=Color(GOLD,focus)
	draw_arc(center,size*.58,0.,TAU,92,trim,3.,true)
	for i in 12:
		var angle:=i*TAU/12.+phase*.24
		draw_arc(center,size*.61,angle+.04,angle+.47,10,trim,2.,true)
		if particles:glint(center+Vector2.from_angle(angle)*size*.61,focus*(15 if i%3==0 else 6))
	var box:=Rect2(center-Vector2.ONE*size*.5,Vector2.ONE*size)
	for d in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]:
		draw_texture_rect(texture,Rect2(box.position+d*3.,box.size),false,trim)
	var tint:=INK.lerp(Color.WHITE,reveal)
	tint.a=appear*(1.-smoothstep(.82,1.,phase))
	draw_texture_rect(texture,box,false,tint)

func payout()->void:
	# Decorative chips do not indicate or change the credited amount.
	for i in (9 if particles else 1):
		var t:=clampf((phase-i*.026)/.77,0.,1.)
		if t<=0. or t>=1.:continue
		var arc:=sin(PI*t)
		var pos:=Vector2(960,290).lerp(WALLET,t*t)
		pos+=Vector2(arc*(i%3-1)*155,arc*(116.+i%4*63.))
		var r:=12.+arc*10.
		draw_set_transform(pos,t*PI*.42,Vector2(1.,.35+.65*absf(cos(t*TAU+i))))
		draw_circle(Vector2(0,4),r+2,Color("763221"))
		draw_circle(Vector2.ZERO,r,GOLD)
		draw_arc(Vector2.ZERO,r*.71,0.,TAU,24,Color("cf7730"),2.,true)
		for j in 6:
			var d:=Vector2.from_angle(j*TAU/6.)
			draw_line(d*r*.77,d*r,CREAM,4.,true)
		draw_set_transform(Vector2.ZERO)
		if particles:glint(pos+Vector2(-9,-7),arc*9.)
	glint(WALLET,42.*smoothstep(.62,.85,phase)*(1.-smoothstep(.85,1.,phase)))

func collect()->void:
	var t:=smoothstep(.04,.88,phase)
	var pos:=origin.lerp(target,t)-Vector2(0,108.*sin(t*PI))
	var size:=lerpf(136.,60.,t)+22.*sin(t*PI)
	var alpha:=1.-smoothstep(.81,1.,phase)
	if particles:
		for j in 6:
			var tail:=maxf(0.,t-(j+1)*.042)
			glint(origin.lerp(target,tail)-Vector2(0,108.*sin(tail*PI)),(10.-j)*sin(phase*PI))
	halo(pos,size*.77,GOLD,alpha)
	draw_texture_rect(texture,Rect2(pos-Vector2.ONE*size*.5,Vector2.ONE*size),false,Color(Color.WHITE,alpha))
	draw_arc(target,28.+25.*phase,0.,TAU,36,Color(CREAM,alpha*smoothstep(.65,.84,phase)),3.,true)

func hammer()->void:
	var drop:=smoothstep(.13,.49,phase)
	var rebound:=sin(PI*smoothstep(.49,1.,phase))
	var alpha:=smoothstep(0.,.14,phase)*(1.-smoothstep(.68,1.,phase))
	var pivot:=target+Vector2(141,-32)
	draw_set_transform(pivot,1.3*(1.-drop)+.24*rebound)
	draw_line(Vector2(-154,0),Vector2(42,0),Color(INK,alpha),32.,true)
	draw_line(Vector2(-154,0),Vector2(42,0),Color("a55926",alpha),24.,true)
	draw_line(Vector2(-108,-5),Vector2(36,-5),Color(GOLD,alpha),3.,true)
	draw_rect(Rect2(-179,-48,76,80),Color(INK,alpha))
	draw_rect(Rect2(-175,-44,68,72),Color("624c8a",alpha))
	draw_rect(Rect2(-175,-44,68,8),Color(CREAM,alpha))
	draw_rect(Rect2(-175,18,68,10),Color(GOLD,alpha))
	draw_circle(Vector2(-141,-9),17,Color(GOLD,alpha))
	draw_circle(Vector2(-134,-14),13,Color("624c8a",alpha))
	draw_set_transform(Vector2.ZERO)
	if phase<=.49:return
	var t:=(phase-.49)/.51
	if flash:halo(target,134.,GOLD,1.-t)
	glint(target,76.*(1.-t))
	if particles:
		for j in 18:
			var v:=Vector2.from_angle(-PI+.21+j*.16)*(80.+(j*71)%116)
			var p:=target+v*t+Vector2(0,79.*t*t)
			draw_line(p,p+v*.11,Color(CREAM if j%2 else GOLD,1.-t),4.,true)

func fracture()->void:
	# Split each die along its own UV seams and give the fragments an arc.
	var t:=smoothstep(.23,1.,phase)
	var fade:=smoothstep(0.,.18,phase)*(1.-smoothstep(.59,1.,phase))
	draw_rect(FULL,Color(INK,fade*.81))
	var path:=[Vector2.ZERO,Vector2(.44,0),Vector2(1,0),Vector2(1,.62),Vector2.ONE,Vector2(.63,1),Vector2(0,1),Vector2(0,.35)]
	for i in 3:
		var pos:=CENTER+Vector2((i-1)*220,abs(i-1)*39)
		var size:=201. if i==1 else 155.
		var pivot:=Vector2(.46+i*.04,.49)
		for j in 8:
			var uv:=PackedVector2Array([pivot,path[j],path[(j+1)%8]])
			var dir:=(uv[1]+uv[2]-pivot*2.).normalized()
			var offset:=dir*(124.+j*6.)*t+Vector2(0,t*t*205.)
			draw_set_transform(pos+offset,(i-1)*.22+t*dir.x*.84)
			var points:=PackedVector2Array([(uv[0]-pivot)*size,(uv[1]-pivot)*size,(uv[2]-pivot)*size])
			draw_polygon(points,PackedColorArray([Color(Color.WHITE,fade)]),uv,DICE[i])
		draw_set_transform(Vector2.ZERO)
