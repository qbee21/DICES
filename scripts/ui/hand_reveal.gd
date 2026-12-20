extends Node2D

const Tray=preload("res://scripts/ui/dice_tray.gd")
const HEAD=preload("res://assets/fonts/russoone.ttf")
const INK:=Color("100a29")
const CORE:=Color("f1faff")
const PINK:=Color("ff37bd")
const CYAN:=Color("00efff")
const VIOLET:=Color("914cff")
var moon:=false
var center_ui:=Vector2(1165,367)

var cards:Array[Dictionary]=[]
var outlines:Array[PackedVector2Array]=[]
var trails:Array[Curve2D]=[]
var centers:Array[Vector2]
var step:=-1
var elapsed:=0.
var seconds:float
var particles:bool
var flash:bool
var mixer:Node
var cue:AudioStreamPlayer

func start(ui,hands:Array)->void:
	moon=ui.moon_table()
	if moon:center_ui=Vector2(960,404)
	particles=ui.prefs.particles
	flash=ui.prefs.flash
	seconds=.45 if ui.prefs.speed==1 else .7
	mixer=ui.sounds
	centers=ui.toss.centers
	for i in centers.size():
		var path:=contour(ui.toss.yaw[i],ui.prefs.tray3d,Tray.MOON_EDGE if moon else Tray.EDGE)
		outlines.append(path)
		if particles:
			var trail:=Curve2D.new()
			for point in path:trail.add_point(point)
			trails.append(trail)
	for hand in hands:
		var winner:=cards.size()==hands.size()-1
		var thousand:bool=hand.id==8 and ui.r.preview.resolved[0]==1
		var title:String=ui.t("thousand" if thousand else "h"+str(hand.id)).to_upper()
		var points:String=("+" if winner else "")+ui.form(hand.score)
		var status:String=ui.t("handWinner" if winner else "handOption").to_upper()
		cards.append({"mask":hand.mask,"title":title,"points":points,"status":status,
			"size":mini(52,ui.fit(HEAD,title,50,536)),"digits":mini(56,ui.fit(HEAD,points,53,330))})
	advance()

func advance()->void:
	step+=1
	if step==cards.size():
		cancel()
		return
	cue=mixer.reveal(step)
	queue_redraw()

func _process(delta:float)->void:
	elapsed+=delta
	if elapsed>=seconds:
		elapsed-=seconds
		advance()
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
	if step<0 or step>=cards.size():return
	var t:=elapsed/seconds
	var card:=cards[step]
	var accent:=PINK if step==cards.size()-1 else CYAN
	var fade:=smoothstep(0.,.065,t)*(1.-smoothstep(.85,1.,t))
	for i in centers.size():
		if card.mask & (1<<i):highlight(i,t,fade,accent)
	# Keep the static score and the temporary card from reading as two awards.
	draw_set_transform(center_ui)
	draw_rect(Rect2(-744,-35,1488,69) if moon else Rect2(-674,-22,1348,45),Color(INK,smoothstep(0.,.04,t) if step==0 else 1.))
	for side in [-1,1]:
		var x:float=side*645.
		draw_line(Vector2(x,0),Vector2.ZERO,Color(VIOLET,.85),2.)
		draw_line(Vector2(x*(1.-t),0),Vector2.ZERO,Color(accent,fade*.9),3.)
		for j in 3:
			var dot:=Vector2(x-side*20*j,0)
			diamond(dot,7.-j*1.5,accent if j==0 else VIOLET)
	banner(card,t,fade,accent)

func highlight(i:int,t:float,fade:float,accent:Color)->void:
	var path:=outlines[i]
	var pulse:=sin(PI*smoothstep(0.,.45,t)) if flash else 0.
	draw_set_transform(centers[i],0.,Vector2.ONE*(1.+.11*(1.-smoothstep(0.,.17,t))))
	draw_polyline(path,Color(VIOLET,fade*.16),37.,true)
	for width in [26.,17.,11.]:
		draw_polyline(path,Color(accent,fade*(.085+pulse*.06)*32./width),width,true)
	draw_polyline(path,Color(accent,fade),8.+pulse*3.,true)
	draw_polyline(path,Color(CORE,fade),2.5,true)
	if particles:
		for j in 2:
			var at:=trails[i].sample_baked(fmod(t+.5*j,1.)*trails[i].get_baked_length())
			var size:=fade*(6.+5.*sin(t*PI))
			draw_line(at-Vector2.UP*size*1.5,at+Vector2.UP*size*1.5,CORE,2.,true)
			diamond(at,size,CORE)

func diamond(at:Vector2,r:float,color:Color)->void:
	if r<.5:return
	draw_colored_polygon(PackedVector2Array([at+Vector2.UP*r,at+Vector2.RIGHT*r*.72,
		at+Vector2.DOWN*r,at+Vector2.LEFT*r*.72]),color)

func banner(card:Dictionary,t:float,fade:float,accent:Color)->void:
	var title_w:=HEAD.get_string_size(card.title,HORIZONTAL_ALIGNMENT_LEFT,-1,card.size).x
	var points_w:=HEAD.get_string_size(card.points,HORIZONTAL_ALIGNMENT_LEFT,-1,card.digits).x
	var tag:=166. if cards.size()>1 else 0.
	var w:=(title_w+points_w+tag)*.5+70.
	var pop:float=Tween.interpolate_value(.68,.32,minf(t,.24),.24,Tween.TRANS_BACK,Tween.EASE_OUT)
	var center:=center_ui+Vector2(0,13.*(1.-smoothstep(0.,.16,t))-9.*smoothstep(.8,1.,t))
	draw_set_transform(center,0.,Vector2.ONE*pop)
	var shape:=PackedVector2Array([Vector2(-w,0),Vector2(-w+31,-37),Vector2(w-31,-37),
		Vector2(w,0),Vector2(w-31,37),Vector2(-w+31,37),Vector2(-w,0)])
	draw_polyline(shape,Color(VIOLET,fade*.19),17.,true)
	draw_polyline(shape,Color(accent,fade*.30),10.,true)
	draw_colored_polygon(shape,Color(INK,fade))
	draw_polyline(shape,Color(accent,fade),4.,true)
	for side in [-1,1]:
		var tip:=Vector2(side*(w+15.+smoothstep(0.,.32,t)*13.),0)
		diamond(tip,14.*fade,CYAN if accent==PINK else PINK)
		for j in [-1,1]:
			draw_line(tip+Vector2(-side*13,j*10),tip+Vector2(-side*30,j*31),Color(accent,fade),4.,true)
	if tag:
		var x:=-w+115.
		letter(card.status,22,Vector2(x,-8),accent,fade)
		for j in cards.size():
			diamond(Vector2(x+22.*(j-(cards.size()-1)*.5),16),8. if j==step else 5.,Color(accent,fade if j<=step else fade*.35))
		draw_line(Vector2(x+83,-20),Vector2(x+83,20),Color(accent,fade*.55),2.)
	letter(card.title,card.size,Vector2(-w+54.+tag+title_w*.5,0),CORE,fade)
	var hit:=smoothstep(.055,.16,t)
	var bounce:=sin(PI*smoothstep(.10,.31,t))
	var pos:=Vector2(w-54.-points_w*.5,9.*(1.-hit)-4.*bounce)
	draw_set_transform(center+pos*pop,0.,Vector2.ONE*pop*(.75+.25*hit+.12*bounce))
	letter(card.points,card.digits,Vector2.ZERO,accent.lerp(CORE,.19),fade*hit)

func letter(value:String,size:int,at:Vector2,color:Color,alpha:float)->void:
	var width:=HEAD.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	at+=Vector2(-width*.5,(HEAD.get_ascent(size)-HEAD.get_descent(size))*.5)
	if size>=30:
		var glow:=VIOLET if color==CORE else color
		draw_string_outline(HEAD,at.round(),value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,5,Color(glow,.14*alpha))
		draw_string_outline(HEAD,at.round(),value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,2,Color(glow,.32*alpha))
	draw_string(HEAD,at.round(),value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color(color,alpha))
