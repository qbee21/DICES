extends Node2D
# Animations consume the committed combat result only.
var origin:Vector2
var destination:Vector2
var frost:bool
var fatal:bool
var toxic:bool
var t:=0.
var color:Color

func start(src:Vector2,dst:Vector2,ice:bool,dead:bool,seconds:float,contact:float=.32,poison:bool=false,lead:float=0.)->void:
	origin=src
	destination=dst
	frost=ice
	fatal=dead
	toxic=poison and not dead
	color=Color("bcf23c" if toxic else ("459bd8" if ice else "f26335"))
	z_index=25
	var tw:=create_tween()
	var delay:=contact+.03 if fatal else .55
	tw.tween_interval(lead+seconds*delay)
	tw.tween_method(step,0.,1.,seconds*(.99-delay))

func step(v:float)->void:
	t=v
	queue_redraw()

func point(v:float)->Vector2:
	return origin.lerp(destination,v)+Vector2(0,-95.*sin(PI*v))

func shard(center:Vector2,angle:float,length:float,tone:Color)->void:
	if length<1.:return
	var axis:=Vector2.from_angle(angle)*length
	var normal:=axis.orthogonal()*.33
	var points:=PackedVector2Array([center-axis+normal,center+axis,center-axis-normal,center-axis+normal])
	draw_colored_polygon(points,tone)
	draw_polyline(points,Color("19191d",tone.a),2.,true)

func _draw()->void:
	if t<=0. or t>=1.:return
	var fade:=1.-smoothstep(.75,1.,t)
	if fatal:
		for i in 16:
			var a:=TAU*i/16.+.18
			var axis:=Vector2.from_angle(a)
			var radius:float=(42.+float(i%4)*19.)
			var center:=origin+axis*radius*(1.+.62*t)
			if frost:center+=Vector2(0.,-133.*t+203.*t*t)
			else:center+=Vector2(0.,148.*t*t)
			shard(center,a+t*4.,(8.+i%3*5.)*fade,color)
		return
	var u:=smoothstep(0.,.82,t)
	for i in 15:
		var v:=maxf(0.,u-i*.025)
		var center:=point(v)
		var axis:=(point(v+.01)-center).normalized()
		var strength:=(1.-i/15.)*fade
		if frost:
			shard(center+axis.orthogonal()*sin(i*1.7)*15.,axis.angle(),23.*strength,color)
		elif toxic:
			var bubble:=center+axis.orthogonal()*sin(v*TAU*3.)*13.
			draw_circle(bubble,17.*strength,Color(color,.81*strength),true,-1.,true)
			draw_circle(bubble-Vector2(4,4)*strength,6.*strength,Color.WHITE,true,-1.,true)
		else:
			var wing:=axis.orthogonal()*17.
			shard(center,axis.angle(),32.*strength,color)
			if i%2==0:shard(center+wing,axis.angle(),18.*strength,Color("f8b62d"))
	if t>.53:
		var flare:=smoothstep(.53,.87,t)
		var hue:=Color(color,fade*flare)
		for j in (6 if frost else 4):
			var a:=j*TAU/(6. if frost else 4.)+(.2 if frost else PI*.25)
			shard(destination+Vector2.from_angle(a)*87.,a,17.*flare*fade,hue)
	if t>.67:
		var v:=(t-.67)/.33
		for j in 8:
			var a:=TAU*j/8.
			shard(destination+Vector2.from_angle(a)*(39.+67.*v),a,19.*fade,color)
