extends Node2D
# One draw pass for all scoring dice. No per-particle timers or run RNG.
var points:Array[Vector2]=[]
var level:=0
var ink:=Color("ffcc72")
var time:=0.

func _process(delta:float)->void:
	time+=delta
	queue_redraw()

func _draw()->void:
	var high:=level>=5
	for i in points.size():
		var at:=points[i]
		var phase:=time*(3. if high else 1.8)+i
		for j in 3:
			draw_circle(at,83.+j*6.+sin(phase)*3.,Color(ink,.11-j*.025),false,8.,true)
		if level<3:continue
		for k in (3 if high else 2):
			var angle:=phase+TAU*k/(3. if high else 2.)
			for j in 10:
				var p:=at+Vector2.from_angle(angle-j*.085)*90.
				draw_circle(p,(6. if high else 4.)-j*.35,Color(ink,1.-.09*j),true,-1.,true)
