extends Node2D
# All positions refer to the hand before the action, including a Hot Dice reroll.
const COLORS=["ffe095","96f4c7","a5d6ff","6affdf","ff9955","dc9aff"]
var combo:int
var hot:bool
var points:Array[Vector2]=[]
var colors:Array[Color]=[]
var paths:Array[PackedVector2Array]=[]
var center:=Vector2.ZERO
var progress:=0.

func start(hand:Dictionary,origins:Array,dice:Array,reroll:bool,seconds:float)->void:
	z_index=14
	combo=hand.id
	hot=reroll
	var slots:=[]
	for i in origins.size():
		if hot or hand.mask&(1<<i):slots.append(i)
	if slots.is_empty():
		queue_free()
		return
	if not hot:
		slots.sort_custom(func(a,b):return hand.resolved[a]<hand.resolved[b])
	var groups:={}
	for i in slots:
		var point:Vector2=origins[i]
		points.append(point)
		center+=point
		colors.append(Color("ffd463") if hot else Color(COLORS[Scoring.family(dice[i].trait_id)]))
		if combo in [3,6] and not hot:
			var value:int=hand.resolved[i]
			if not groups.has(value):groups[value]=[]
			groups[value].append(point)
	center/=points.size()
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
		var color:=Color("82ffdd" if j==0 else "ffd374")
		for i in range(1,path.size()):
			var f:=clampf(reach*(path.size()-1)-(i-1),0.,1.)
			if f==0.:continue
			var a:=path[i-1]
			var b:=a.lerp(path[i],f)
			draw_line(a,b,Color(color,.24*fade),14.,true)
			draw_line(a,b,Color(color,fade),4.,true)
			draw_circle(b,7.,Color("fff9d6",fade))
	for i in points.size():
		var phase:=clampf(progress*1.52-i*.13 if combo==5 and not hot else progress,0.,1.)
		if phase<=0.:continue
		var radius:=67.+phase*(110. if hot else 45.)
		draw_arc(points[i],radius,0.,TAU,48,Color(colors[i],sin(phase*PI)*.87),5.,true)
		if hot or combo==8:
			for k in 8:
				var ray:=Vector2.from_angle(k*TAU/8.+i)
				draw_line(points[i]+ray*radius,points[i]+ray*(radius+26.*fade),Color(colors[i],fade),4.,true)
	if not hot and combo>=7:
		for i in (2 if combo==8 else 1):
			var phase:=progress-i*.17
			if phase>0.:draw_arc(center,30.+520.*phase,0.,TAU,96,Color("ffe994",fade*.76),9.-i*5.,true)
