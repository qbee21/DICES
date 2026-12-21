extends Node2D
# The Button keeps the localized text, native hit area, shortcuts and focus.
const FONT=preload("res://assets/fonts/russoone.ttf")
const INK=Color("090b1a")
const GOLD=Color("ffcc45")
const RED=Color("ed6249")
const TEAL=Color("247666")
var control:Button
var action:String
var caption:String
var pixels:int
var animate:bool
var motion:Tween
var lift:=0.0:
	set(value):
		lift=value
		queue_redraw()

func padding(key:String,h:int)->int:
	if key in ["new","continue"]:return 142
	if key=="exit":return 44
	return 90 if h>70 else 76

func setup(b:Button,key:String,sz:int,moving:bool)->void:
	control=b
	action=key
	caption=b.text.to_upper()
	pixels=sz
	animate=moving
	b.clip_text=true
	for state in ["normal","hover","pressed","disabled","focus","hover_pressed"]:
		b.add_theme_stylebox_override(state,StyleBoxEmpty.new())
	for suffix in ["","_hover","_pressed","_disabled","_focus","_hover_pressed"]:
		b.add_theme_color_override("font"+suffix+"_color",Color.TRANSPARENT)
	if b.disabled:return
	b.mouse_entered.connect(highlight.bind(true))
	b.mouse_exited.connect(highlight.bind(false))
	b.focus_entered.connect(queue_redraw)
	b.focus_exited.connect(queue_redraw)
	b.button_down.connect(queue_redraw)
	b.button_up.connect(queue_redraw)

func highlight(active:bool)->void:
	var goal:=1.0 if active else 0.0
	if motion and motion.is_valid():motion.kill()
	if not animate:
		lift=goal
		return
	motion=create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	motion.tween_property(self,"lift",goal,.17 if active else .12)

func box(rect:Rect2,radius:int,color:Color)->void:
	var style:=StyleBoxFlat.new()
	style.bg_color=color
	style.set_corner_radius_all(radius)
	style.draw(get_canvas_item(),rect)

func _draw()->void:
	var size:=control.size
	var big:=action in ["continue","new"]
	var down:=control.button_pressed
	var rad:=roundi(size.y*.18)
	var rect:=Rect2(Vector2(0,3 if down else 0),size)
	var bg:=Color("24163d")
	if action=="continue":bg=Color("ffb600")
	if action=="new":bg=Color("1647bd")
	if control.disabled:bg=Color("392f4b")
	var edge:=Color("95889b") if control.disabled else GOLD.lerp(Color.WHITE,lift*.38)
	bg=bg.darkened(.13) if down else bg.lightened(lift*.055)
	if control.has_focus():box(rect.grow(5),rad+5,Color("fff3bc"))
	box(Rect2(rect.position+Vector2(0,5),size),rad,Color("08041dcc"))
	box(rect,rad,edge.darkened(.42))
	rect.size.y-=4
	box(rect,rad,edge)
	box(rect.grow(-3),rad-3,bg.lightened(.34))
	var surface:=rect.grow(-3)
	surface.position.y+=3
	surface.size.y-=3
	box(surface,rad-3,bg)
	var center:=rect.get_center()
	if big:
		for side in [-1,1]:
			var p:=center+Vector2(side*(size.x*.5-44),0)
			var points:=PackedVector2Array()
			for i in 8:points.append(p+Vector2.from_angle(PI*i/4)*(4 if i%2 else 14))
			draw_colored_polygon(points,Color("fff3b7") if not control.disabled else edge)
	elif action!="exit":
		var offset:=48 if size.y>70 else 38
		icon(Vector2(offset,center.y),.93 if size.y>70 else .74)
		center.x+=offset*.62
	lettering(center,big)

func lettering(center:Vector2,big:bool)->void:
	var width:=FONT.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x
	var base:=Vector2(-width*.5,(FONT.get_ascent(pixels)-FONT.get_descent(pixels))*.5)
	var depth:=pixels*.37*lift
	# Lift the white face while unfolding two solid print layers underneath.
	var pose:=Transform2D(-.035,Vector2.ONE,.16,center+Vector2(1,-depth*.45))
	draw_set_transform_matrix(pose)
	var stroke:=7 if big else 4
	if depth>.1:
		for i in [2,1]:
			var at:=base+Vector2(0,depth*i*.5)
			FONT.draw_string_outline(get_canvas_item(),at,caption,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels,stroke,INK)
			draw_string(FONT,at,caption,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels,TEAL if i==2 else RED)
	FONT.draw_string_outline(get_canvas_item(),base,caption,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels,stroke,INK)
	draw_string(FONT,base,caption,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels,Color("b1a8bc") if control.disabled else Color.WHITE)
	draw_set_transform_matrix(Transform2D.IDENTITY)

func icon(center:Vector2,factor:float)->void:
	draw_set_transform(center,0,Vector2.ONE*factor)
	match action:
		"learn":
			draw_colored_polygon(PackedVector2Array([Vector2(-27,-5),Vector2(0,-18),Vector2(27,-5),Vector2(0,7)]),GOLD)
			draw_colored_polygon(PackedVector2Array([Vector2(-15,4),Vector2(0,11),Vector2(15,4),Vector2(15,14),Vector2(0,20),Vector2(-15,14)]),GOLD)
			draw_line(Vector2(23,-5),Vector2(23,11),GOLD,3,true)
		"journal":
			for s in [-1,1]:
				draw_colored_polygon(PackedVector2Array([Vector2(s*2,-14),Vector2(s*21,-18),Vector2(s*21,13),Vector2(s*2,17)]),GOLD)
				draw_line(Vector2(s*2,21),Vector2(s*25,17),GOLD,2,true)
		"stats":
			for i in 3:
				var h:int=[22,38,29][i]
				draw_rect(Rect2(i*16-21,18-h,11,h),GOLD)
		"options":
			for i in 8:
				var v:=Vector2.from_angle(i*PI/4.)
				draw_line(v*14,v*23,GOLD,10,true)
			draw_arc(Vector2.ZERO,13,0,TAU,32,GOLD,11,true)
		"setting":
			draw_arc(Vector2.ZERO,20,0,TAU,40,GOLD,3,true)
			draw_line(Vector2(-20,0),Vector2(20,0),GOLD,3,true)
			draw_set_transform(center,0,Vector2(.5,1)*factor)
			draw_arc(Vector2.ZERO,20,0,TAU,40,GOLD,4,true)
		"gallery18":
			var corners:=PackedVector2Array()
			for i in 7:corners.append(Vector2.from_angle(PI*i/3-PI/2)*22)
			draw_polyline(corners,GOLD,3,true)
			for i in [1,3,5]:draw_line(Vector2.ZERO,corners[i],GOLD,3,true)
		"drills20":
			for s in [-1,1]:
				draw_line(Vector2(-s*19,19),Vector2(s*19,-19),GOLD,6,true)
				draw_line(Vector2(-s*20,5),Vector2(-s*5,20),GOLD,4,true)
		"hall":
			draw_rect(Rect2(-18,-12,36,32),GOLD, false,4)
			draw_rect(Rect2(-8,0,16,20),GOLD)
			draw_colored_polygon(PackedVector2Array([Vector2(-25,-11),Vector2(0,-23),Vector2(25,-11)]),GOLD)
	draw_set_transform_matrix(Transform2D.IDENTITY)
