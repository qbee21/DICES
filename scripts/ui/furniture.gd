extends Node2D
# Layered rails for the dice tray and the shop. Coordinates use the UI canvas.
var shelf:=false
const WOOD:=Color("663c30")
const BRASS:=Color("dfad62")
const DARK:=Color("0a201f")
const FELT:=Color("155146")

func slab(x:float,y:float,w:float,h:float,col:Color,rad:float=12.)->void:
	var style:=StyleBoxFlat.new()
	style.bg_color=col
	style.set_corner_radius_all(roundi(rad))
	draw_style_box(style,Rect2(x,y,w,h))

func rivet(pos:Vector2)->void:
	draw_circle(pos,7,DARK,true,-1,true)
	draw_circle(pos,5,BRASS,true,-1,true)
	draw_circle(pos-Vector2(1,2),2,Color("ffedac"),true,-1,true)

func rail(x:float,y:float,w:float)->void:
	slab(x-3,y-3,w+6,44,Color("081812"),11)
	slab(x,y,w,34,WOOD,9)
	slab(x,y,w,13,Color("a3613d"),7)
	slab(x+4,y+2,w-8,3,Color("d6945b"),2)
	slab(x+12,y+18,w-24,2,Color("462b29"),1)
	for end in [x+22,x+w-22]:
		slab(end-15,y,30,34,Color("aa723c"),6)
		slab(end-15,y,30,13,BRASS,5)
		rivet(Vector2(end,y+22))

func _draw()->void:
	if shelf:
		slab(35,302,1850,550,DARK,24)
		slab(47,313,1826,513,Color("392923"),18)
		for j in 17:
			slab(53+107*j,317,104,493,Color("50332a") if j%2 else WOOD,3)
			for k in 4:
				var p:=Vector2(62+107*j+23*k,322+17*((k+j)%5))
				draw_line(p,p+Vector2(2,340-31*k),Color("3a1c193d"),3)
		rail(31,734,1858)
		rail(31,852,1858)
		return
	slab(450,340,1425,476,Color("051914"),42)
	slab(456,342,1413,456,WOOD,40)
	slab(461,343,1403,444,Color("996342"),38)
	slab(471,347,1383,440,BRASS,33)
	slab(475,350,1375,434,DARK,32)
	slab(481,356,1363,422,FELT,27)
	slab(489,364,1347,406,Color("195b4980"),27)
	for x in [467,1858]:
		for y in [379,566,750]:rivet(Vector2(x,y))
	for x in [521,1799]:
		for y in [471,686]:
			var p:=Vector2(x,y)
			draw_colored_polygon(PackedVector2Array([p+Vector2(0,-16),p+Vector2(8,0),p+Vector2(0,16),p+Vector2(-8,0)]),Color("9bc89480"))
