extends Node2D
# One draw pass for all scoring dice. No per-particle timers or run RNG.
var points:Array[Vector2]=[]
var level:=0
var ink:=Color("f8b62d")
var time:=0.

func _process(delta:float)->void:
	time+=delta
	queue_redraw()

func _draw()->void:
	var high:=level>=5
	var steps:=clampi(level-1,1,3)
	for i in points.size():
		var at:=points[i]
		var phase:=time*(4. if high else 2.4)+i
		for side in [-1,1]:
			for j in steps:
				var p:=at+Vector2(side*(90.+5.*sin(phase-j*.44)),13.*j-32.)
				var end:=p+Vector2(side*(15.-j*3.),-6.)
				draw_line(p,end,Color("19191d"),9.,true)
				draw_line(p,end,Color("f26335") if high and j==0 else ink,5.,true)
