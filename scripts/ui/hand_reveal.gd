extends Node2D

const Tray=preload("res://scripts/ui/dice_tray.gd")
const HEAD=preload("res://assets/fonts/russoone.ttf")
const INK:=Color("19191d")
const CORE:=Color("f5e9ce")
const GOLD:=Color("f8b62d")
const CYAN:=Color("459bd8")
const ORANGE:=Color("f26335")
var moon:=false
var center_ui:=Vector2(1165,367)

var card:Dictionary
var outlines:Array[PackedVector2Array]=[]
var rare:=false
var centers:Array[Vector2]
var elapsed:=0.
var seconds:float
var particles:bool
var flash:bool
var mixer:Node
var cue:AudioStreamPlayer

func start(ui,hand:Dictionary)->void:
	moon=ui.moon_table()
	if moon:
		var name_label:=ui.layer.get_node_or_null("CourtHand") as Label
		if name_label:
			var tw:=name_label.create_tween()
			tw.tween_property(name_label,"scale",Vector2.ONE*1.07,.08)
			tw.tween_property(name_label,"scale",Vector2.ONE,.15)
	particles=ui.prefs.particles
	flash=ui.prefs.flash
	seconds=.45 if ui.prefs.speed==1 else .7
	mixer=ui.sounds
	centers=ui.toss.centers
	rare=hand.id>=7
	for i in centers.size():
		var path:=contour(ui.toss.yaw[i],ui.prefs.tray3d,Tray.MOON_EDGE if moon else Tray.EDGE)
		outlines.append(path)
	card=caption(ui,hand)
	cue=mixer.reveal(0)
	queue_redraw()

# The score engine already resolved upgrades, wild faces and tie breaks.
static func caption(ui,hand:Dictionary)->Dictionary:
	var thousand:bool=hand.id==8 and hand.resolved[0]==1
	var title:String=ui.t("thousand" if thousand else "h"+str(hand.id)).to_upper()
	var points:String="+"+ui.form(hand.score)
	return {"mask":hand.mask,"title":title,"points":points,
		"size":mini(52,ui.fit(HEAD,title,50,536)),"digits":mini(56,ui.fit(HEAD,points,53,330))}

func _process(delta:float)->void:
	elapsed+=delta
	if elapsed>=seconds:
		cancel()
	else:queue_redraw()

func cancel()->void:
	hide()
	set_process(false)
	queue_free()
	stop_cue()

func _exit_tree()->void:
	stop_cue()

func stop_cue()->void:
	if is_instance_valid(cue) and cue.playing and is_instance_valid(mixer) and cue.stream==mixer.foley.chime:
		cue.stop()
	cue=null

# Trace the silhouette of the rounded core. In the 3D tray the visible
# side adds vertical extent and the orthographic camera compresses depth.
static func contour(yaw:float,spatial:bool,edge:float=Tray.EDGE)->PackedVector2Array:
	var path:=PackedVector2Array()
	var half:=edge*35.5 if spatial else 41.
	var radius:=edge*14.5 if spatial else 18.
	var angle:=-yaw if spatial else yaw*.66
	for j in 64:
		var normal:=Vector2.from_angle((j+.5)*TAU/64.)
		var plane:=Vector2(normal.x,normal.y*cos(Tray.TILT)) if spatial else normal
		var corner:=plane.rotated(-angle).sign().rotated(angle)*half
		if spatial:corner.y=corner.y*cos(Tray.TILT)+signf(normal.y)*half*sin(Tray.TILT)
		path.append(corner+normal*(radius+6.))
	path.append(path[0])
	return path

func _draw()->void:
	var t:=elapsed/seconds
	var fade:=smoothstep(0.,.065,t)*(1.-smoothstep(.85,1.,t))
	for i in centers.size():
		if card.mask & (1<<i):highlight(i,t,fade)
	if moon:return
	# Keep the static score and the temporary card from reading as two awards.
	draw_set_transform(center_ui)
	draw_rect(Rect2(-674,-22,1348,45),Color(INK,smoothstep(0.,.04,t)))
	for side in [-1,1]:
		for j in 3:
			var x:float=side*(643.-j*42.-t*84.)
			var y:=12.*(j-1)
			draw_line(Vector2(x,y),Vector2(0,y),Color(ORANGE if j==1 else GOLD,fade),6.-j,true)
	banner(t,fade)

func highlight(i:int,t:float,fade:float)->void:
	var path:=outlines[i]
	var pulse:=sin(PI*smoothstep(0.,.45,t)) if flash else 0.
	draw_set_transform(centers[i],0.,Vector2.ONE*(1.+.11*(1.-smoothstep(0.,.17,t))))
	draw_polyline(path,Color(INK,fade),16.+pulse*3.,true)
	draw_polyline(path,Color(ORANGE if rare else GOLD,fade),9.+pulse*3.,true)
	if not particles:return
	var rays:=6 if rare else 3
	var move:=smoothstep(0.,.52,t)
	for j in rays:
		var ray:=Vector2.from_angle(PI*(-.85+.68*j/(rays-1)))
		var origin:=ray*(92.+move*17.)
		var edge:=ray.orthogonal()*(4.-move*3.)
		var end:=origin+ray*(11.+(21. if rare else 12.)*(1.-move))
		draw_colored_polygon(PackedVector2Array([origin+edge,end,origin-edge]),Color(CORE,fade*(1.-move)))

func banner(t:float,fade:float)->void:
	var title_w:=HEAD.get_string_size(card.title,HORIZONTAL_ALIGNMENT_LEFT,-1,card.size).x
	var points_w:=HEAD.get_string_size(card.points,HORIZONTAL_ALIGNMENT_LEFT,-1,card.digits).x
	var w:=(title_w+points_w)*.5+70.
	var pop:float=Tween.interpolate_value(.68,.32,minf(t,.24),.24,Tween.TRANS_BACK,Tween.EASE_OUT)
	var center:=center_ui+Vector2(0,13.*(1.-smoothstep(0.,.16,t))-9.*smoothstep(.8,1.,t))
	var shape:=PackedVector2Array([Vector2(-w+22,-37),Vector2(w,-37),Vector2(w-22,37),Vector2(-w,37),Vector2(-w+22,-37)])
	draw_set_transform(center+Vector2(7,7),0.,Vector2.ONE*pop)
	draw_colored_polygon(shape,Color(ORANGE,fade))
	draw_set_transform(center,0.,Vector2.ONE*pop)
	draw_colored_polygon(shape,Color(GOLD if rare else CORE,fade))
	var split:=-w+70.+title_w
	draw_colored_polygon(PackedVector2Array([Vector2(split+13,-37),shape[1],shape[2],Vector2(split-9,37)]),Color(INK,fade))
	draw_polyline(shape,Color(INK,fade),7.,true)
	letter(card.title,card.size,Vector2(-w+44.+title_w*.5,0),INK,fade)
	var hit:=smoothstep(.055,.16,t)
	var bounce:=sin(PI*smoothstep(.10,.31,t))
	var pos:=Vector2(w-42.-points_w*.5,9.*(1.-hit)-4.*bounce)
	draw_set_transform(center+pos*pop,0.,Vector2.ONE*pop*(.75+.25*hit+.12*bounce))
	letter(card.points,card.digits,Vector2.ZERO,GOLD,fade*hit)

func letter(value:String,size:int,at:Vector2,color:Color,alpha:float)->void:
	var width:=HEAD.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	at+=Vector2(-width*.5,(HEAD.get_ascent(size)-HEAD.get_descent(size))*.5)
	draw_string(HEAD,at.round()+Vector2(2,3),value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color(ORANGE,.61*alpha))
	draw_string(HEAD,at.round(),value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color(color,alpha))
