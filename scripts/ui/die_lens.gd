extends Control

# Orthographic inspection camera. The unit die is centered on the origin.
const Art=preload("res://scripts/ui/die_art.gd")
const NORMALS:=[Vector3.UP,Vector3.BACK,Vector3.RIGHT,Vector3.LEFT,Vector3.FORWARD,Vector3.DOWN]
signal picked(side:int)
var view:SubViewport
var body:MeshInstance3D
var camera:Camera3D
var pressing:=false
var dragged:=false
var press_origin:=Vector2.ZERO
var zoom:=1.
var color:=Color("52b788")
var live:=false
var animate:=true
var spin:Tween

func setup(d:Dictionary,values:Array,quality:int,moving:bool,reflections:bool,side:int,accent:Color,amount:float,three:bool)->void:
	color=accent
	animate=moving
	mouse_filter=Control.MOUSE_FILTER_STOP if three else Control.MOUSE_FILTER_IGNORE
	mouse_default_cursor_shape=Control.CURSOR_DRAG
	if not three:return
	view=SubViewport.new()
	view.size=Vector2i(size) if quality>0 else Vector2i(size*.72)
	view.transparent_bg=true
	view.own_world_3d=true
	view.gui_disable_input=true
	view.msaa_3d=Viewport.MSAA_4X if quality==2 else (Viewport.MSAA_2X if quality else Viewport.MSAA_DISABLED)
	add_child(view)
	camera=Camera3D.new()
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.position=Vector3(0,0,4)
	view.add_child(camera)
	camera.current=true
	body=MeshInstance3D.new()
	view.add_child(body)
	Art.decorate(body,d,values,quality,moving,true,reflections)
	live=Art.live(d,quality,moving)
	var screen:=TextureRect.new()
	screen.size=size
	screen.mouse_filter=Control.MOUSE_FILTER_IGNORE
	screen.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	screen.texture=view.get_texture()
	add_child(screen)
	adjust(amount)
	look(side,false)

func redraw()->void:
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS if live else SubViewport.UPDATE_ONCE

func adjust(amount:float)->void:
	if not camera:return
	zoom=clampf(amount,.72,1.29)
	camera.size=2.15/zoom
	redraw()

func look(side:int,smooth:bool=true)->void:
	if not body:return
	if spin and spin.is_valid():spin.kill()
	var normal:Vector3=NORMALS[side]
	var align:=Basis(Vector3.UP,PI) if side==4 else Basis(Quaternion(normal,Vector3.BACK))
	var target:=Basis(Vector3.RIGHT,.40)*Basis(Vector3.UP,-.54)*align
	if smooth and animate:
		var source:=body.basis.orthonormalized()
		spin=create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		spin.tween_method(func(t:float):
			body.basis=source.slerp(target,t)
			redraw(),0.,1.,.22)
	else:
		body.basis=target
		redraw()

func face_at(pt:Vector2)->int:
	var pos:=(pt-.5*size)*camera.size/size.y
	var inv:=body.basis.transposed()
	var start:=inv*Vector3(pos.x,-pos.y,3.)
	var dir:=inv*Vector3.FORWARD
	var hit:Variant=AABB(-Vector3.ONE*.5,Vector3.ONE).intersects_ray(start,dir)
	if hit==null:return -1
	var index:=-1
	var best:=-1.
	for i in 6:
		var normal:Vector3=NORMALS[i]
		var dot:=normal.dot(hit)
		if dot>best and normal.dot(dir)<0.:
			index=i
			best=dot
	return index

func _gui_input(event:InputEvent)->void:
	if not body:return
	if event is InputEventMouseButton:
		if event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			adjust(zoom+(.09 if event.button_index==MOUSE_BUTTON_WHEEL_UP else -.09))
			accept_event()
		if event.button_index==MOUSE_BUTTON_LEFT:
			var click:bool=pressing and not dragged and not event.pressed
			pressing=event.pressed
			press_origin=event.position
			dragged=false
			accept_event()
			if click:
				var chosen:=face_at(event.position)
				if chosen>=0:picked.emit(chosen)
	elif event is InputEventMouseMotion and pressing:
		if not dragged and press_origin.distance_to(event.position)<4.:return
		dragged=true
		if spin and spin.is_valid():spin.kill()
		var delta:Vector2=(event.position-press_origin)*.009
		press_origin=event.position
		body.basis=(Basis(Vector3.UP,delta.x)*Basis(Vector3.RIGHT,delta.y)*body.basis).orthonormalized()
		redraw()
		accept_event()

func _draw()->void:
	var center:=size*.5
	var ink:=Color("141318")
	draw_set_transform(center,-.13)
	# Offset screen print and torn strips of tape behind the sample.
	for i in 9:
		var w:=240.+42.*sin(i*7.9)
		var y:=-191.+i*42.
		draw_rect(Rect2(-w+11.,y+11.,w*2.,48.),ink)
		draw_rect(Rect2(-w,y,w*2.,48.),Color(color,.35 if i%3 else .29))
	for row in 16:
		for col in 8:
			var dot:=Vector2(-261.+col*17.+(row%2)*8.,-113.+row*17.)
			draw_circle(dot,4.-col*.36,Color(ink,.55),true,-1.,true)
			draw_circle(-dot,4.-col*.36,Color(ink,.55),true,-1.,true)
	draw_set_transform(center+Vector2(12.,size.y*.335),0.,Vector2(1.,.165))
	draw_circle(Vector2.ZERO,178.*zoom,Color(ink,.86),true,-1.,true)
