extends Node2D
# Layered rails for the dice tray.
const WOOD:=Color("663c30")
const BRASS:=Color("dfad62")
const DARK:=Color("130f2b")
const FELT:=Color("471544")

func slab(x:float,y:float,w:float,h:float,col:Color,rad:float=12.)->void:
	var style:=StyleBoxFlat.new()
	style.bg_color=col
	style.set_corner_radius_all(roundi(rad))
	draw_style_box(style,Rect2(x,y,w,h))

func rivet(pos:Vector2)->void:
	draw_circle(pos,7,DARK,true,-1,true)
	draw_circle(pos,5,BRASS,true,-1,true)
	draw_circle(pos-Vector2(1,2),2,Color("ffedac"),true,-1,true)

func _draw()->void:
	slab(450,340,1425,476,DARK,42)
	slab(456,342,1413,456,WOOD,40)
	slab(461,343,1403,444,Color("996342"),38)
	slab(471,347,1383,440,BRASS,33)
	slab(475,350,1375,434,DARK,32)
	slab(481,356,1363,422,FELT,27)
	slab(489,364,1347,406,Color("531b5880"),27)
	for x in [467,1858]:
		for y in [379,566,750]:rivet(Vector2(x,y))
	for x in [521,1799]:
		for y in [471,686]:
			var p:=Vector2(x,y)
			draw_colored_polygon(PackedVector2Array([p+Vector2(0,-16),p+Vector2(8,0),p+Vector2(0,16),p+Vector2(-8,0)]),Color("9bc89480"))
