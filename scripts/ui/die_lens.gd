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
var color:=Color("82ebc8")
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
	var env:=Environment.new()
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("dfedea")
	env.ambient_light_energy=.42
	camera.environment=env
	view.add_child(camera)
	camera.current=true
	for i in 2:
		var lamp:=DirectionalLight3D.new()
		lamp.rotation_degrees=Vector3(-39,-38,0) if not i else Vector3(12,65,0)
		lamp.light_energy=.94 if not i else .45
		lamp.light_color=Color("ffefdb" if not i else "a0d9fc")
		view.add_child(lamp)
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
	var radius:=size.y*.445
	for i in 19:
		draw_circle(center,radius*(1.15-.054*i),Color(color,.011),true,-1,true)
	for r in [radius-21.,radius,radius+8.]:
		draw_arc(center,r,0.,TAU,152,Color(color,.17),1.6,true)
	for i in 72:
		var unit:=Vector2.from_angle(i*PI/36.)
		var main:=i%6==0
		draw_line(center+unit*(radius-(18 if main else 7)),center+unit*radius,Color(color,.58 if main else .25),3. if main else 1.8,true)
	for side in [-1,1]:
		var start:=center+Vector2(side*(radius+17),0.)
		var finish:=center+Vector2(side*(size.x*.5-10),0.)
		draw_line(start,finish,Color(color,.26),1.8)
		draw_circle(start,4.,color)
	draw_set_transform(center+Vector2(0.,radius*.79),0.,Vector2(1.,.16))
	for i in 10:draw_circle(Vector2.ZERO,178.-9.*i,Color(.005,.04,.04,.089))
