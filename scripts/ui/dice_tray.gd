extends Node3D

# Pixels in the logical 1920x1080 canvas. One world unit spans 100 pixels.
const D=preload("res://scripts/core/data.gd")
const ORIGIN:=Vector2(410,340)
const SIZE:=Vector2i(1500,740)
const CENTER:=Vector2(1160,710)
const TILT:=0.31
const EDGE:=1.17
const Toss=preload('res://scripts/ui/toss.gd')
var toss:Toss
const TOPS:=[Vector3.ZERO,Vector3.UP,Vector3.BACK,Vector3.RIGHT,Vector3.LEFT,Vector3.FORWARD,Vector3.DOWN]
const IVORY=preload("res://assets/shaders/ivory.gdshader")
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
	var env:=Environment.new()
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("f9ebdb")
	env.ambient_light_energy=.37
	camera.environment=env
	add_child(camera)
	camera.current=true
	for i in 2:
		var light:=DirectionalLight3D.new()
		light.rotation_degrees=Vector3(-56,-36,0) if not i else Vector3(-32,145,0)
		light.light_energy=.86 if not i else .37
		light.light_color=Color("fff6df") if not i else Color("94e5ff")
		add_child(light)
	var cube:=BoxMesh.new()
	cube.subdivide_depth=11
	cube.subdivide_height=11
	cube.subdivide_width=11
	var plane:=PlaneMesh.new()
	plane.size=Vector2(2.34,2.34)
	for i in 5:
		for is_body in [true,false]:
			var node:=MeshInstance3D.new()
			node.mesh=cube if is_body else plane
			var mat:=ShaderMaterial.new()
			mat.shader=IVORY if is_body else CONTACT
			node.material_override=mat
			add_child(node)
			if is_body:bodies.append(node)
			else:shadows.append(node)
		pose(i,Vector2.ZERO,Basis.IDENTITY,0.)

func attitude(i:int,value:int)->Basis:
	var turn:=Basis(Vector3.RIGHT,PI) if value==6 else Basis(Quaternion(TOPS[value],Vector3.UP))
	return Basis(Vector3.UP,toss.yaw[i])*turn

func pose(i:int,ground:Vector2,rot:Basis,lift:float)->void:
	var dz:float=(ground.y-CENTER.y+sin(TILT)*EDGE*50.)/(100*cos(TILT))
	# Support height follows the lowest rotating corner, even at contact.
	var h:float=(.355*(absf(rot.x.y)+absf(rot.y.y)+absf(rot.z.y))+.145)*EDGE
	var pos:=Vector3((ground.x-CENTER.x)*.01,h+lift,dz)
	bodies[i].transform=Transform3D(rot.scaled(Vector3.ONE*EDGE),pos)
	shadows[i].position=Vector3(pos.x+.07,0,dz+.05)
	shadows[i].material_override.set_shader_parameter("strength",.82/(1.+lift*.8))

func redraw()->void:
	if get_viewport() is SubViewport:get_viewport().render_target_update_mode=SubViewport.UPDATE_ONCE

func stop()->void:
	if motion and motion.is_valid():motion.kill()
	idle=true

func present(values:Array,held:int,state:Dictionary,active:bool)->void:
	stop()
	for i in 5:
		bodies[i].visible=i<values.size()
		shadows[i].visible=i<values.size()
		if i>=values.size():continue
		var trait_id:int=state.dice[i].trait_id
		var faces:=[1,2,3,4,5,6]
		tops[i]=values[i]
		if active and i<state.faces.size():
			# Preserve physical side faces. Only the scoring face gets a wildcard or trade.
			for j in 6:faces[j]=D.face(state,i,j)
			tops[i]=state.faces[i]+1
			faces[tops[i]-1]=values[i]
		var tint:=Color("fff1cb")
		if trait_id:tint=tint.lerp(Color.from_hsv(fmod(trait_id*.618,1.),.63,1.),.63)
		var mat:ShaderMaterial=bodies[i].material_override
		mat.set_shader_parameter("faces_a",Vector3(faces[0],faces[1],faces[2]))
		mat.set_shader_parameter("faces_b",Vector3(faces[3],faces[4],faces[5]))
		mat.set_shader_parameter("enamel",tint)
		mat.set_shader_parameter("ink_strength",1. if active else .48)
		pose(i,toss.centers[i],attitude(i,tops[i]),0.)
		var shade:=shadows[i]
		shade.rotation.y=toss.yaw[i]
		shade.material_override.set_shader_parameter("tint",Color("ffb52e") if held&(1<<i) else Color("010706"))
	redraw()

func play(values:Array,held:int,seconds:float)->void:
	stop()
	if seconds<=0:return
	idle=false
	frame(0.,values,held)
	motion=create_tween()
	motion.tween_method(frame.bind(values.duplicate(),held),0.,1.,seconds)
	motion.tween_callback(func():idle=true)

func frame(t:float,values:Array,held:int)->void:
	for i in values.size():
		if held&(1<<i):continue
		var point:=toss.position(i,t)
		var rot:=toss.rotation(i,t)*attitude(i,tops[i])
		pose(i,Vector2(point.x,point.y),rot,point.z)
	redraw()

func lift_die(i:int,seconds:float)->void:
	stop()
	if seconds<=0:return
	idle=false
	var travel:=func(t:float):
		pose(i,toss.centers[i],attitude(i,tops[i]),.47*sin(PI*t))
		redraw()
	motion=create_tween()
	motion.tween_method(travel,0.,1.,seconds)
	motion.tween_callback(func():idle=true)
