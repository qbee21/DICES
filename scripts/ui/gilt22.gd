extends Node2D
# Decorative shapes live underneath standard focusable Controls.
const GOLD=Color("f8b62d")
const EDGE=Color("f26335")
const NIGHT=Color("19191d")
var extent:=Vector2.ZERO
var fill:=NIGHT
var trim:=GOLD
var kind:="plate"
var hot:=false
var lit:=false
var seed_id:=0

func outline(inset:float,cut:float,drop:float=0.)->PackedVector2Array:
	var x:=extent.x-inset
	var y:=extent.y-inset+drop
	var t:=inset+drop
	var d:=minf(cut,(y-t)*(.26 if extent.y<50 else .48))
	return PackedVector2Array([Vector2(inset+d,t),Vector2(x-d,t),Vector2(x,t+d),
		Vector2(x,y-d),Vector2(x-d,y),Vector2(inset+d,y),Vector2(inset,y-d),Vector2(inset,t+d)])

func bevel(inset:float,cut:float,top:Color,base:Color,dy:float=0.)->void:
	draw_polygon(outline(inset,cut,dy),PackedColorArray([top,top,top,base,base,base,base,top]))

func star(p:Vector2,s:float,c:Color)->void:
	var v:=PackedVector2Array()
	for i in 8:v.append(p+Vector2.from_angle(PI*i/4.)*s*(.30 if i%2 else 1.))
	draw_colored_polygon(v,c)

func oval(p:Vector2,w:float,h:float,c:Color)->void:
	draw_set_transform(p,0.,Vector2(1.,h/w))
	draw_circle(Vector2.ZERO,w,c,true,-1,true)
	draw_set_transform(Vector2.ZERO)

func _draw()->void:
	var mid:=extent*.5
	var ink:=trim.lightened(.42) if hot else trim
	var bg:=fill.lightened(.13) if hot else fill
	match kind:
		"relic":
			oval(mid+Vector2(0,58),80,9,Color("08080a"))
			for j in 17:
				var dir:=Vector2.from_angle(PI*j/17.)
				for side in [-1,1]:
					draw_line(mid+side*dir*60,mid+side*dir*Vector2(104,69),Color(ink,.3),3 if j%2 else 1,true)
		"pedestal":
			oval(mid+Vector2(0,11),mid.x,mid.y,Color("090519ae"))
			oval(mid+Vector2(0,6),mid.x,mid.y,EDGE)
			oval(mid+Vector2(0,3),mid.x,mid.y,ink)
			oval(mid,mid.x,mid.y,ink.lightened(.3))
			oval(mid,mid.x-4,mid.y-3,fill)
			if lit:
				for i in 5:
					draw_set_transform(mid,0.,Vector2(1.,mid.y/mid.x))
					draw_arc(Vector2.ZERO,mid.x+i*2,0,TAU,64,Color(ink,.42-i*.08),6,true)
					draw_set_transform_matrix(Transform2D.IDENTITY)
		"base":
			oval(mid,128,19,Color("14151ac8"))
			for k in 4:
				draw_line(mid+Vector2(-87+k*36,9),mid+Vector2(-56+k*36,8),Color(GOLD,.8),4,true)
		"target":
			var tri:=PackedVector2Array([Vector2(-19,-8),Vector2(19,-8),Vector2(0,14)])
			draw_colored_polygon(tri,Color("ffde58"))
			draw_polyline(tri+PackedVector2Array([tri[0]]),Color("fff9bc"),3.,true)
		"ring":
			for j in 7:
				draw_set_transform(Vector2.ZERO,0.,Vector2(1.,.72))
				draw_arc(Vector2.ZERO,90.,0,TAU,64,Color(trim,.05+j*.026),35.-j*5.,true)
			draw_arc(Vector2.ZERO,90.,0,TAU,64,Color("b8ffe6"),4.,true)
			draw_set_transform(Vector2.ZERO)
		"vial":
			draw_rect(Rect2(mid-Vector2(30,40),Vector2(60,86)),NIGHT)
			draw_rect(Rect2(mid-Vector2(26,35),Vector2(52,77)),bg if lit else Color("626368"))
			for h in [-37,39]:
				draw_rect(Rect2(mid+Vector2(-27,h),Vector2(54,6)),Color("f5e9ce"))
			draw_line(mid+Vector2(-18,-29),mid+Vector2(-18,-5),Color.WHITE,.9)
		"chips":
			for i in range(clampi(seed_id,1,6)):
				var p:=mid+Vector2((i%3-1)*2,12-i*5)
				draw_rect(Rect2(p-Vector2(50,23),Vector2(100,50)),Color("163328"))
				draw_rect(Rect2(p-Vector2(47,20),Vector2(94,43)),Color("52b788"))
				draw_rect(Rect2(p-Vector2(41,15),Vector2(82,33)),NIGHT,false,3)
				draw_circle(p,13,NIGHT)
				draw_rect(Rect2(p-Vector2(8,20),Vector2(16,43)),GOLD)
		"card":
			bevel(0,7,NIGHT,NIGHT,5)
			bevel(0,7,ink,ink)
			bevel(4,4,bg,bg)
			if not lit:draw_circle(mid,19,ink,false,5,true)
		"key":
			bevel(0,9,NIGHT,NIGHT,7)
			bevel(0,9,Color("f5e9ce") if lit else ink,ink)
			bevel(4,7,NIGHT,NIGHT)
			bevel(8,4,bg,bg)
			draw_line(Vector2(15,extent.y-11),extent-Vector2(15,11),Color(NIGHT,.35),5,true)
		_:
			bevel(0,6,NIGHT,NIGHT,5)
			bevel(0,6,ink,ink)
			bevel(3,3,bg,bg)
