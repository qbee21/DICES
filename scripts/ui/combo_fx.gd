extends Node2D
# All positions refer to the hand before the action, including a Hot Dice reroll.
const COLORS=["f5e9ce","f8b62d","f26335","52b788","459bd8","a36bd4"]
var combo:int
var hot:bool
var points:Array[Vector2]=[]
var colors:Array[Color]=[]
var paths:Array[PackedVector2Array]=[]
var centers:=PackedVector2Array()
var progress:=0.

func start(hand:Dictionary,origins:Array,dice:Array,reroll:bool,seconds:float)->void:
	z_index=14
	combo=hand.id
	hot=reroll
	centers=PackedVector2Array(origins)
	var slots:=[]
	for i in origins.size():
		if hand.mask&(1<<i):slots.append(i)
	if slots.is_empty():
		queue_free()
		return
	if not hot:
		slots.sort_custom(func(a,b):return hand.resolved[a]<hand.resolved[b])
	var groups:={}
	for i in slots:
		var point:Vector2=origins[i]
		points.append(point)
		colors.append(Color("f8b62d") if hot else Color(COLORS[Scoring.family(dice[i].trait_id)]))
		if combo in [3,6] and not hot:
			var value:int=hand.resolved[i]
			if not groups.has(value):groups[value]=[]
			groups[value].append(point)
	if not hot:
		if groups:
			var hubs:=PackedVector2Array()
			for group in groups.values():
				var hub:=Vector2.ZERO
				for point in group:hub+=point
				hubs.append(hub/group.size())
				if group.size()==3:group.append(group[0])
				paths.append(PackedVector2Array(group))
			if combo==6:paths.append(hubs)
		elif combo in [2,4,5]:
			var line:=PackedVector2Array(points)
			if combo==4:line.append(points[0])
			paths.append(line)
	var anim:=create_tween()
	anim.tween_method(func(t:float):progress=t;queue_redraw(),0.,1.,seconds)
	anim.tween_callback(queue_free)

func _draw()->void:
	var fade:=1.-smoothstep(.48,1.,progress)
	for j in paths.size():
		var path:=paths[j]
		var reach:=clampf(progress*1.65 if combo==5 else (progress-(.28 if j==2 else 0.))*4.,0.,1.)
		var color:=Color("52b788" if j==0 else "f8b62d")
		for i in range(1,path.size()):
			var f:=clampf(reach*(path.size()-1)-(i-1),0.,1.)
			if f==0.:continue
			var a:=path[i-1]
			var b:=a.lerp(path[i],f)
			var visible:=links(a,b,centers)
			if visible.is_empty():continue
			draw_multiline(visible,Color("19191d",fade),12.,true)
			draw_multiline(visible,Color(color,fade),6.,true)
	for i in points.size():
		var phase:=clampf(progress*1.52-i*.13 if combo==5 and not hot else progress,0.,1.)
		if phase<=0.:continue
		var rare:=hot or combo>=7
		var count:=12 if rare else 4
		var radius:=76.+phase*(66. if rare else 26.)
		for j in count:
			var ray:=Vector2.from_angle((j+.5)*TAU/count)
			var at:=points[i]+ray*radius
			var length:=30. if rare else 15.
			var tip:=at+ray*length*sin(phase*PI)
			draw_line(at,tip,Color("19191d",fade),10.,true)
			draw_line(at,tip,Color(colors[i],fade),5.,true)

# Clip each connecting stroke at the edge of every die, including non-scoring
# dice between the two endpoints. Otherwise a third die can look selected.
static func links(a:Vector2,b:Vector2,dice:PackedVector2Array)->PackedVector2Array:
	const RADIUS:=79.
	var axis:=(b-a).normalized()
	var length:=a.distance_to(b)
	var gaps:Array[Vector2]=[]
	for die in dice:
		var offset:=die-a
		var distance:=absf(offset.cross(axis))
		if distance>=RADIUS:continue
		var along:=offset.dot(axis)
		var half:=sqrt(RADIUS*RADIUS-distance*distance)
		gaps.append(Vector2(along-half,along+half))
	gaps.sort()
	gaps.append(Vector2(length,length))
	var strokes:=PackedVector2Array()
	var start:=0.
	for gap in gaps:
		var end:=minf(gap.x,length)
		if start<end:
			strokes.append(a+axis*start)
			strokes.append(a+axis*end)
		if end>=length:break
		start=maxf(start,gap.y)
	return strokes
