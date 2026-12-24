extends "res://scripts/ui/workshop.gd"

const Figurine=preload("res://scripts/ui/figurine.gd")
const Block=preload("res://scripts/ui/block.gd")
const FRONT=Vector3(PI/2,0,0)
const GOLD="ffbd4e"
const TEAL="146157"
const STATIONS={
	"menu":[Vector3(-1.8,3.8,9.3),Vector3(-1.9,1.05,-1.6),35.],
	"hall":[Vector3(.1,5.1,10.5),Vector3(.0,1.85,-1.7),44.],
	"round":[Vector3(-2,15,12),Vector3(-2,0,-.39),31.],
	"shelf10":[Vector3(.0,3.26,1.9),Vector3(0,3.38,-9.),43.],
	"trophies":[Vector3(1.,3.43,1.),Vector3(11.9,3.23,1.),42.],
	"combos":[Vector3(-1.,3.46,-1.),Vector3(-11.9,3.37,-1.),42.],
	"dice":[Vector3(1.,3.43,1.),Vector3(11.9,3.23,1.),42.],
	"collection":[Vector3(1.,3.43,1.),Vector3(11.9,3.23,1.),42.]
}
var camera:Camera3D
var display_root:Node3D
var cast:Array[Figurine]=[]
var cast_key:=""
var moon:=false
var boss22:=false

static func spot22(i:int,team:bool,boss:bool)->Vector2:
	return Vector2((738 if not i else 1182) if team else (720 if boss else 817),225)

var eyes_on:=""
var flight:Tween
var animating:=false
var moving:=true
var elapsed:=0.
var tick:=0.
var kick:=0.
var shake_power:=0.
var lamps:Array[MeshInstance3D]=[]
var dust:MultiMeshInstance3D
var particles_allowed:=true

const WINDOW=preload("res://assets/shaders/block_sky.gdshader")
var mural:Sprite3D
# Horizon, upper glass, enamel, key light, rim, lantern, felt, ambient.
const HOURS=[
	["ffcf80","4889c1","ffda84","ffe7c0","73ddff","ffac51","363e42","c8d9ef"],
	["fe9655","521c56","ffe488","ffce9d","9ecfff","ff8338","46444a","ffcab4"],
	["42c1b6","291152","fff59e","ffe59f","52f5bf","f6c443","313643","bfedd6"],
	["9458dc","161948","84efff","f6ceff","7decff","b678ff","282835","c0b9f4"]
]
var chapter20:=-1
var glass20:ShaderMaterial
var lamps20:Array[OmniLight3D]=[]
var key_light:DirectionalLight3D
var edge_light:DirectionalLight3D

func chapter(index:int)->void:
	var slot:=posmod(index,4)
	if slot==chapter20:return
	chapter20=slot
	mural.texture=Block.skyline(slot*2+1)
	mural.pixel_size=34./mural.texture.get_width()
	var colors:Array=HOURS[slot]
	for i in 3:glass20.set_shader_parameter(["horizon","zenith","jewel"][i],Color(colors[i]))
	glass20.set_shader_parameter("season",slot)
	key_light.light_color=Color(colors[3])
	edge_light.light_color=Color(colors[4])
	camera.environment.ambient_light_color=Color(colors[7])
	for light in lamps20:light.light_color=Color(colors[5])
	for glow in lamps:glow.material_override.set_shader_parameter("tint",Color(colors[5]))
	mat("196455",FELT).set_shader_parameter("paint",Color(colors[6]))
	mat("ffdd73",LIT).set_shader_parameter("paint",Color(colors[5]).lightened(.39))
	mat(GEM,LIT).set_shader_parameter("paint",Color(colors[2]))
	redraw()

func _ready()->void:
	camera=Camera3D.new()
	add_child(camera)
	camera.current=true
	camera.near=.08
	camera.far=62
	var env:=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("111523")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("b1c9ea")
	env.ambient_light_energy=.42
	camera.environment=env
	var sun:=DirectionalLight3D.new()
	add_child(sun)
	key_light=sun
	sun.layers=3
	sun.rotation_degrees=Vector3(-53,-29,0)
	sun.light_energy=.78
	sun.light_color=Color("ffe2b1")
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=30.
	sun.shadow_opacity=.63
	sun.shadow_bias=.06
	var rim:=DirectionalLight3D.new()
	add_child(rim)
	edge_light=rim
	rim.layers=3
	rim.rotation_degrees=Vector3(-23,154,0)
	rim.light_color=Color("64dcff")
	rim.light_energy=.51
	display_root=Node3D.new()
	add_child(display_root)
	glass20=mat(BLUE,GLASS)
	glass20.shader=WINDOW
	batching=true
	backlot()
	bake()
	set_cast(["boss1"])
	spawn_dust()
	chapter(0)
	station("hall",0.,true,true)
	
func billboard(texture:Texture2D,at:Vector3,width:float,angle:float)->Sprite3D:
	var art:=Sprite3D.new()
	art.texture=texture
	art.pixel_size=width/texture.get_width()
	art.position=at
	art.rotation.y=angle
	art.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR
	add_child(art)
	return art

func backlot()->void:
	box(Vector3(0,-.17,0),Vector3(34,.3,32),"196455",FELT)
	box(Vector3(0,7,-14),Vector3(38,18,.1),BLUE,GLASS)
	mural=billboard(Block.skyline(1),Vector3(0,2.4,-12),34,0.)
	billboard(preload("res://assets/block/shop.png"),Vector3(12,4,1),15,-PI/2)
	billboard(preload("res://assets/block/menu.png"),Vector3(-12,4,-1),15,PI/2)
	for side in [-1,1]:
		box(Vector3(side*5,0,0),Vector3(.13,.01,18),BONE)
		box(Vector3(0,0,side*9),Vector3(10,.01,.13),BONE)
		box(Vector3(side*7,3.8,-8),Vector3(.19,7.6,.19),INK)
		# Stacked speakers.
		box(Vector3(side*5.2,1.52,-6),Vector3(1.95,3.06,1.45),INK)
		for j in 2:
			var center:=Vector3(side*5.2,.82+j*1.41,-5.24)
			wheel(center,1.28,.06,BRASS,METAL,FRONT)
			wheel(center+Vector3.BACK*.06,1.20,.1,DARK,FLAT,FRONT)
			wheel(center+Vector3.BACK*.13,.5,.1,"515054",METAL,FRONT)
	box(Vector3(0,.01,0),Vector3(10,.01,.1),BONE)
	wheel(Vector3.ZERO,4,.03,BONE)
	wheel(Vector3.UP*.012,3.8,.03,"196455",FELT)
	billboard(preload("res://assets/block/logo.png"),Vector3(0,3.86,-8.7),6.,0.)
	box(Vector3(0,6.1,-8),Vector3(14,.05,.05),INK)
	for i in 8:
		var at:=Vector3(-6.3+i*1.8,5.75,-8)
		box(at+Vector3.UP*.2,Vector3(.04,.3,.04),INK)
		jewel(at,.23,"ffdd73",LIT)
		lamps.append(halo(at,4.35,"ffac38",.55))
		var lamp:=OmniLight3D.new()
		lamp.position=at
		lamp.omni_range=3.
		lamps20.append(lamp)
		add_child(lamp)

func set_cast(ids:Array)->void:
	var key:=",".join(ids)
	if key==cast_key:return
	cast_key=key
	for pawn in cast:
		remove_child(pawn)
		pawn.queue_free()
	cast.clear()
	for id in ids:
		var actor:=Figurine.new()
		add_child(actor)
		actor.build(id)
		for mesh in actor.find_children("*","GeometryInstance3D",true,false):mesh.layers=2
		actor.phase=float(cast.size())*2.
		cast.append(actor)

func place_cast(hostile_index:int,health:Array)->void:
	for i in cast.size():
		var actor:=cast[i]
		var trans:=Transform3D.IDENTITY
		var battle:=eyes_on=="round"
		actor.visible=battle or eyes_on in ["hall","menu"]
		actor.alive=not battle or health.is_empty() or health[i]>0
		actor.hostile=i==hostile_index
		if battle:
			var uv:=(spot22(i,cast.size()==2,boss22) if moon else Vector2(552+446*i,258))/Vector2(1920,1080)
			var pos:=Vector3((uv.x-.5)*16.*2.*tan(deg_to_rad(15.5))*16./9.,(.5-uv.y)*16.*2.*tan(deg_to_rad(15.5)),-16)
			trans=pose("round")*Transform3D(Basis.from_euler(Vector3(-.12,-.08,.0)),pos)
			trans.basis=trans.basis.scaled(Vector3.ONE*(.302 if actor.hostile else .28))
			if moon:trans.basis=trans.basis.scaled(Vector3.ONE*1.67)
			if not actor.alive:
				if moon:actor.visible=false
				else:trans.basis=trans.basis.scaled(Vector3.ONE*.46)
		else:
			var x:=0. if cast.size()==1 else (-1.88 if not i else 1.88)
			trans=Transform3D(Basis(Vector3.UP,-.22-x*.14),Vector3(x,1.38,-1.44))
		actor.neutral=trans
		actor.recoil=0.
		actor.animate(0.,moving)

func spawn_dust()->void:
	dust=MultiMeshInstance3D.new()
	var mm:=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.mesh=primitive("orb")
	mm.instance_count=76
	dust.multimesh=mm
	dust.material_override=mat("ffdb83",LIT)
	dust.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(dust)

func pose(place:String)->Transform3D:
	var shot:Array=STATIONS[place]
	return Transform3D(Basis.IDENTITY,shot[0]).looking_at(shot[1],Vector3.UP)

func redraw()->void:
	if get_viewport() is SubViewport:get_viewport().render_target_update_mode=SubViewport.UPDATE_ONCE

func settle()->void:
	if flight and flight.is_valid():flight.kill()
	flight=null
	animating=false
	if eyes_on:
		camera.transform=pose(eyes_on)
		camera.fov=STATIONS[eyes_on][2]
	redraw()

func station(place:String,seconds:float,motion:bool,particles:bool)->void:
	set_process(true)
	moving=motion
	glass20.set_shader_parameter("time_light",elapsed if motion else 0.)
	particles_allowed=particles
	elapsed=elapsed if moving else 0.
	if flight and flight.is_valid():flight.kill()
	kick=0.
	camera.h_offset=0.
	camera.v_offset=0.
	var old:=eyes_on
	eyes_on=place
	display_root.visible=place in ["hall","menu"]
	if old==place or seconds<=0. or not moving:
		settle()
	else:
		animating=true
		var start:=camera.transform
		var prev_fov:=camera.fov
		var end:=pose(place)
		var blend:=func(t:float):
			camera.transform=start.interpolate_with(end,t)
			camera.fov=lerpf(prev_fov,STATIONS[place][2],t)+sin(t*PI)*2.6
			redraw()
		flight=create_tween()
		flight.tween_method(blend,0.,1.,seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		flight.tween_callback(func():animating=false;flight=null;redraw())
	dust.visible=particles_allowed and moving and place in ["hall","menu","shelf10","trophies"]
	for lamp_glow in lamps:lamp_glow.scale=Vector3.ONE*4.35
	place_cast(0,[])
	redraw()

func pause_render()->void:
	settle()
	set_process(false)
	get_viewport().render_target_update_mode=SubViewport.UPDATE_DISABLED

func kick_camera()->void:
	if moving and eyes_on=="round":
		kick=.17
		shake_power=1.
		redraw()

func _process(dt:float)->void:
	if not moving:return
	if not animating and not dust.visible and eyes_on not in ["round","hall","menu"]:return
	tick+=dt
	if not animating and not kick and tick<.033 and not cast.any(func(a):return a.recoil>0.):return
	var step:=tick
	elapsed+=step
	glass20.set_shader_parameter("time_light",elapsed)
	tick=0.
	if kick>0.:
		kick=maxf(0.,kick-step)
		var power:=.046*shake_power*pow(kick/.17,2.)
		camera.h_offset=power*sin(kick*92.)
		camera.v_offset=power*cos(kick*64.)
	for pawn in cast:
		if pawn.get_parent()==self and pawn.visible and pawn.alive:pawn.animate(step,true)
	if dust.visible:
		for i in dust.multimesh.instance_count:
			var pos:=Vector3(10.*sin(i*41.7)+sin(elapsed*.34+i)*.3,fmod(i*1.81+elapsed*.19,8.),4.-fmod(i*1.788,12.))
			var size:=.014+.018*(1.+sin(elapsed*1.4+i))
			dust.multimesh.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*size),pos))
	for i in lamps.size():lamps[i].scale=Vector3.ONE*(4.35+.108*sin(elapsed*2.7+i)+.061*sin(elapsed*5.2+i))
	redraw()
