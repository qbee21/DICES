extends Control

const DECK=preload("res://assets/block/radio/deck.svg")
const Heat=preload("res://scripts/core/heat26.gd")
const GOLD:=Color("ffbf30")
const ALERT:=Color("ff6044")
const INK:=Color("17151a")
const PAPER:=Color("fff1cd")

var tries:int
var bolts:int
var forecast:bool
var heat:int
var cap:int
var cones:Array[Node2D]=[]
var pulse:Tween
var motion:bool

func setup(ui,hit:Dictionary)->void:
	position=Vector2(0,827)
	size=Vector2(409,253)
	clip_contents=true
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	motion=not ui.prefs.reduced and ui.prefs.speed!=2
	tries=ui.s.tries
	bolts=ui.s.bolts
	heat=Heat.value(ui.s)
	cap=Heat.limit(ui.s)
	var marks:int=hit.get("marks",bolts)
	forecast=marks!=bolts or hit.get("cursed",false) or hit.get("elements22",{}).get("dark",false)
	var guard:=Heat.guard_percent(heat)
	var color:=ALERT if guard else (GOLD if heat>=4 else PAPER)
	if tries>3:ui.label("×"+str(tries),62,915,61,42,29,GOLD)
	if forecast:ui.label("%d→%d"%[bolts,marks],162,914,65,43,23,ALERT)
	var meter:Label=ui.label("%d/%d"%[heat,cap],282,905 if guard else 915,69,39,26,color)
	meter.set_meta("heat26",heat)
	var note:String=ui.t("limit26" if heat>=cap else "heat26")+"   "+meter.text
	if guard:
		ui.label("−%d%%"%guard,282,939,69,26,20,ALERT)
		note+="   "+ui.t("resist26")+" "+str(guard)+"%"
	ui.tip(ui.panel(26,902,105,66,Color.TRANSPARENT),ui.t("tries")+"   "+str(tries))
	ui.tip(ui.panel(132,902,98,66,Color.TRANSPARENT),ui.t("bolts")+"   %d/3\n"%bolts+ui.t("burn"))
	ui.tip(ui.panel(232,902,126,66,Color.TRANSPARENT),note+"\n"+ui.t("heatHelp26"))
	for x in [52,336]:
		var cone:=Node2D.new()
		cone.position=Vector2(x,222)
		cone.draw.connect(_cone.bind(cone))
		add_child(cone)
		cones.append(cone)

func beat(strength:float)->void:
	if not motion:return
	if pulse:pulse.kill()
	pulse=create_tween().set_parallel()
	for cone in cones:
		var peak:=1.+.135*clampf(strength,0.,1.)
		pulse.tween_property(cone,"scale",Vector2.ONE*peak,.056).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		pulse.tween_property(cone,"scale",Vector2.ONE,.19).set_delay(.056).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _draw()->void:
	draw_texture_rect(DECK,Rect2(Vector2.ZERO,size),false)
	for i in 3:
		if tries<=3 or i==0:_lamp(Vector2(36+31*i,92),tries>i,false)
		if not forecast or i==0:_lamp(Vector2(137+30*i,92),i<bolts or forecast,true)
	# Each vertical column is a thermometer segment, not a random music level.
	for i in cap:
		var tone:=GOLD if i<5 else ALERT
		var w:=43./cap
		for row in 2+floori(5.*i/cap):
			draw_rect(Rect2(237+i*w,124-6*row,w-1.,4),tone if i<heat else Color("695746"))
	for cone in cones:
		var center:=cone.position
		draw_circle(center,74.,INK)
		draw_circle(center,70.,Color("f9d6a5"))
		draw_circle(center,65.,Color("856959"))
		draw_circle(center,60.,Color("100e11"))
		draw_arc(center,68.,-2.36,-.62,24,PAPER,2.,true)
		for j in 4:
			var screw:=center+Vector2.from_angle(-2.75+j*.79)*67.
			draw_circle(screw,3.,INK)
			draw_line(screw-Vector2(1,1),screw+Vector2(1,1),PAPER,1.)

func _lamp(pos:Vector2,lit:bool,bolt:bool)->void:
	var color:=ALERT if bolt else GOLD
	var frame:=PackedVector2Array([pos+Vector2(5,0),pos+Vector2(27,0),pos+Vector2(22,33),pos+Vector2(0,33)])
	var fill:=Color("3d191b") if bolt else GOLD
	draw_colored_polygon(frame,fill if lit else INK)
	frame.append(frame[0])
	if lit:
		draw_polyline(frame,Color(color,.16),8.,true)
	draw_polyline(frame,color if lit else Color("958374"),2.,true)
	if bolt:
		var glyph:=PackedVector2Array()
		for p in [Vector2(14,4),Vector2(22,4),Vector2(15,14),Vector2(20,14),Vector2(6,29),Vector2(11,18),Vector2(6,18)]:glyph.append(pos+p)
		draw_colored_polygon(glyph,color if lit else Color("97897b"))
	elif lit:
		draw_line(pos+Vector2(8,4),pos+Vector2(22,4),PAPER,3.)
		draw_line(pos+Vector2(8,4),pos+Vector2(5,26),PAPER,2.)

func _cone(node:Node2D)->void:
	node.draw_circle(Vector2.ZERO,51.,Color("342d2c"))
	node.draw_circle(Vector2.ZERO,46.,Color("57453b"))
	node.draw_circle(Vector2.ZERO,41.,Color("2b2627"))
	for row in range(-9,10):
		for col in range(-8,9):
			var dot:=Vector2(col*6+3*(row&1),row*5)
			if dot.length_squared()<2025.:node.draw_circle(dot,2.1,Color("110f13"))
	node.draw_circle(Vector2.ZERO,23.,INK)
	node.draw_circle(Vector2.ZERO,19.,Color("867261"))
	node.draw_circle(Vector2(1,2),17.,Color("282326"))
	node.draw_arc(Vector2.ZERO,18.,-2.8,-1.1,14,Color("eac397"),2.,true)
