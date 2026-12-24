extends Node3D

# Pixels in the logical 1920x1080 canvas. One world unit spans 100 pixels.
const D=preload("res://scripts/core/data.gd")
const ORIGIN:=Vector2(170,340)
const SIZE:=Vector2i(1740,740)
const CENTER:=Vector2(1040,710)
const TILT:=0.31
const EDGE:=1.17
const MOON_EDGE:=1.335
const Toss=preload('res://scripts/ui/toss.gd')
var toss:Toss
const TOPS:=[Vector3.ZERO,Vector3.UP,Vector3.BACK,Vector3.RIGHT,Vector3.LEFT,Vector3.FORWARD,Vector3.DOWN]
const Art=preload("res://scripts/ui/die_art.gd")
var quality:int=2
var animated:bool=true
var reflections:bool=true
var ticking:bool=false
var since:=0.
const CONTACT=preload("res://assets/shaders/contact.gdshader")
var bodies:Array[MeshInstance3D]=[]
var shadows:Array[MeshInstance3D]=[]
var motion:Tween
var idle:=true
var tops:=[1,2,3,4,5]

func _ready()->void:
	var camera:=Camera3D.new()
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=SIZE.y/100.0
	camera.position=Vector3(0,14*cos(TILT),14*sin(TILT))
	camera.rotation.x=TILT-PI/2
	add_child(camera)
	camera.current=true
	var plane:=PlaneMesh.new()
	plane.size=Vector2(2.34,2.34)
	for i in 5:
		for is_body in [true,false]:
			var node:=MeshInstance3D.new()
			node.mesh=Art.shell(0,quality) if is_body else plane
			node.visible=false
			var mat:=ShaderMaterial.new()
			mat.shader=Art.SKIN if is_body else CONTACT
			node.material_override=mat
			add_child(node)
			if is_body:bodies.append(node)
			else:shadows.append(node)
		pose(i,Vector2.ZERO,Basis.IDENTITY,0.)

func attitude(i:int,value:int)->Basis:
	var turn:=Basis(Vector3.RIGHT,PI) if value==6 else Basis(Quaternion(TOPS[value],Vector3.UP))
	return Basis(Vector3.UP,toss.yaw[i])*turn

func pose(i:int,ground:Vector2,rot:Basis,lift:float,factor:float=1.)->void:
	var edge:=(MOON_EDGE if toss and toss.playfield==Toss.MOON else EDGE)*factor
	var dz:float=(ground.y-CENTER.y+sin(TILT)*edge*50.)/(100*cos(TILT))
	# Support height follows the lowest rotating corner, even at contact.
	var h:float=(.355*(absf(rot.x.y)+absf(rot.y.y)+absf(rot.z.y))+.145)*edge
	var pos:=Vector3((ground.x-CENTER.x)*.01,h+lift,dz)
	bodies[i].transform=Transform3D(rot.scaled(Vector3.ONE*edge),pos)
	shadows[i].scale=Vector3.ONE*factor
	shadows[i].position=Vector3(pos.x+.095,0,dz+.081)
	shadows[i].material_override.set_shader_parameter("strength",.82/(1.+lift*.8))

func redraw()->void:
	if get_viewport() is SubViewport:get_viewport().render_target_update_mode=SubViewport.UPDATE_ONCE

func _process(delta:float)->void:
	if not ticking or not idle:return
	since+=delta
	if since>=1./30.:
		since=0.
		redraw()

func stop()->void:
	ticking=false
	_cancel()

func _cancel()->void:
	if motion and motion.is_valid():motion.kill()
	idle=true

func present(values:Array,held:int,state:Dictionary,active:bool)->void:
	stop()
	for i in 5:
		bodies[i].visible=i<values.size()
		shadows[i].visible=i<values.size()
		if i>=values.size():continue
		var die:Dictionary=state.dice[i]
		var faces:=[1,2,3,4,5,6]
		tops[i]=values[i]
		if active and i<state.faces.size():
			# Preserve physical side faces. Only the scoring face gets a wildcard or trade.
			for j in 6:faces[j]=D.face(state,i,j)
			tops[i]=state.faces[i]+1
			faces[tops[i]-1]=values[i]
		Art.decorate(bodies[i],die,faces,quality,animated,active,reflections)
		ticking=ticking or Art.live(die,quality,animated)
		pose(i,toss.centers[i],attitude(i,tops[i]),0.)
		var shade:=shadows[i]
		shade.rotation.y=toss.yaw[i]
		shade.material_override.set_shader_parameter("tint",Color("f8b62d") if held&(1<<i) else Color("121116"))
	redraw()

func play(values:Array,held:int,seconds:float)->void:
	_cancel()
	if seconds<=0:return
	idle=false
	frame(0.,values,held)
	motion=create_tween()
	motion.tween_method(frame.bind(values.duplicate(),held),0.,1.,seconds)
	motion.tween_callback(func():idle=true)

func frame(t:float,values:Array,held:int)->void:
	for i in values.size():
		if held&(1<<i):continue
		var factor:=toss.fly_scale(i,t)
		bodies[i].visible=factor>0.
		shadows[i].visible=factor>0.
		if factor==0.:continue
		var point:=toss.position(i,t)
		var rot:=toss.rotation(i,t)*attitude(i,tops[i])
		pose(i,Vector2(point.x,point.y),rot,point.z,factor)
	redraw()

func lift_die(i:int,seconds:float)->void:
	_cancel()
	if seconds<=0:return
	idle=false
	var travel:=func(t:float):
		pose(i,toss.centers[i],attitude(i,tops[i]),.47*sin(PI*t))
		redraw()
	motion=create_tween()
	motion.tween_method(travel,0.,1.,seconds)
	motion.tween_callback(func():idle=true)

func emphasize(mask:int,rare:bool,seconds:float)->void:
	if not animated or not mask or seconds<=0.:return
	_cancel()
	var base:=MOON_EDGE if toss.playfield==Toss.MOON else EDGE
	var pop:=func(t:float):
		var pulse:float=sin(PI*t)*(0.13 if rare else .08)
		for i in bodies.size():
			if mask&(1<<i):bodies[i].scale=Vector3.ONE*base*(1.+pulse)
		redraw()
	motion=create_tween()
	motion.tween_method(pop,0.,1.,minf(seconds*.6,.22))
