extends Node2D
# Decorative shapes live underneath standard focusable Controls.
const GOLD=Color("f6c868")
const EDGE=Color("9b5526")
const NIGHT=Color("141130")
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
			var radius:=extent.y*.46
			for i in range(10,0,-1):
				draw_circle(mid,radius*i*.12,Color(ink,.031),true,-1,true)
			for i in 16:
				var v:=Vector2.from_angle(PI*i/8.)
				draw_line(mid+v*radius*.63,mid+v*radius*.98,Color(GOLD,.40),1.5,true)
			draw_arc(mid,radius*.92,0,TAU,64,Color(ink,.54),2,true)
			for side in [-1,1]:
				star(mid+Vector2(side*radius*1.22,-7),9,GOLD)
				star(mid+Vector2(side*radius*1.05,29),4,ink)
			oval(mid+Vector2(0,radius*.84),radius*.91,10,Color("090419aa"))
			oval(mid+Vector2(0,radius*.83),radius*.76,6,Color(ink,.63))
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
			oval(mid+Vector2(0,20),142,28,Color("08041d9c"))
			for j in 17:
				oval(mid+Vector2(0,16-j),126,27,GOLD if j in [1,14] else Color("33204f"))
			oval(mid,118,23,Color("573771"))
			oval(mid,109,20,Color("231739"))
			star(mid+Vector2(0,21),10,GOLD)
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
			var c:=mid+Vector2(0,14)
			oval(c+Vector2(0,37),38,8,Color("08041d9c"))
			draw_circle(c,37,Color("dcd7ff"),true,-1,true)
			draw_circle(c,33,Color("453960"),true,-1,true)
			if lit:
				draw_circle(c+Vector2(0,4),29,bg.darkened(.33),true,-1,true)
				oval(c+Vector2(0,-6),30,10,bg.lightened(.13))
				draw_arc(c,30,.49,2.38,24,bg,4,true)
			draw_arc(c,33,3.21,4.14,16,Color("fffafc"),5,true)
			draw_arc(c,30,5.47,6.17,16,Color("aaa0d1"),3,true)
			draw_rect(Rect2(c.x-15,c.y-56,30,24),Color("e1cbff"))
			draw_rect(Rect2(c.x-11,c.y-55,22,22),Color("53415f"))
			draw_rect(Rect2(c.x-12,c.y-62,24,17),Color("af6340"))
			oval(c-Vector2(0,62),12,4,Color("ffc485"))
			draw_rect(Rect2(c.x-19,c.y-49,38,7),GOLD)
			oval(c+Vector2(-20,-14),4,7,Color.WHITE)
		"chips":
			for i in range(clampi(seed_id,1,6)):
				var p:=mid+Vector2((i%3-1)*3,22-i*10)
				oval(p+Vector2(0,8),57,23,Color("771433"))
				oval(p,57,23,Color("e04054"))
				for k in 10:
					var v:=Vector2.from_angle(TAU*k/10.)
					draw_line(p+v*Vector2(39,16),p+v*Vector2(55,22),Color("fff0cb"),10.,true)
				oval(p,38,16,Color("572443"))
				oval(p,34,14,Color("fcce6a"))
		"card":
			bevel(0,12,Color("090718"),Color("0c061e"),7)
			bevel(0,12,ink,EDGE)
			bevel(4,10,bg.lightened(.12),bg)
			bevel(10,9,ink.darkened(.24),EDGE)
			bevel(12,8,bg,bg.lightened(.12))
			for xy in [Vector2(21,21),Vector2(extent.x-21,21),extent-Vector2(21,21),Vector2(21,extent.y-21)]:
				star(xy,8,ink)
			var r:=minf(mid.x,mid.y)
			for k in 24:
				var v:=Vector2.from_angle(TAU*k/24.)
				draw_line(mid+v*r*.4,mid+v*r*(.88 if k%2 else .75),Color(ink,.55),1.6,true)
			draw_arc(mid,r*.68,0,TAU,64,ink,2,true)
			if not lit:star(mid,r*.40,ink)
		"key":
			bevel(0,35,Color("361744"),Color("120b29"),9)
			bevel(0,35,Color("fff3ae") if lit else ink,EDGE)
			bevel(4,33,EDGE,ink)
			bevel(7,31,bg.lightened(.28),bg.darkened(.4))
			bevel(13,28,bg.darkened(.04),bg)
			draw_line(Vector2(51,9),Vector2(extent.x-51,9),Color(1,1,1,.65),2,true)
			if extent.x>310:
				for sign_x in [-1,1]:star(mid+Vector2(sign_x*(mid.x-38),0),11,ink)
		_:
			bevel(0,19,Color("090620b9"),Color("0b051cda"),5)
			bevel(0,19,ink,ink.darkened(.18))
			bevel(3,18,bg.lightened(.05),bg)
			for sign_x in [-1,1]:star(mid+Vector2(sign_x*(mid.x-2),0),8.,ink)
