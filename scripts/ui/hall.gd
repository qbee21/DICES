extends "res://scripts/ui/workshop.gd"

const Figurine=preload("res://scripts/ui/figurine.gd")
const IVORY=preload("res://assets/shaders/ivory.gdshader")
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

const WINDOW=preload("res://assets/shaders/window20.gdshader")
# Horizon, upper glass, enamel, key light, rim, lantern, felt, ambient.
const HOURS=[
	["4777fa","2d165b","ffda84","ffe7c0","73ddff","ffac51","53235e","c8d9ef"],
	["fe9655","521c56","ffe488","ffce9d","9ecfff","ff8338","612448","ffcab4"],
	["42c1b6","291152","fff59e","ffe59f","52f5bf","f6c443","482157","bfedd6"],
	["9458dc","161948","84efff","f6ceff","7decff","b678ff","48396e","c0b9f4"]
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
	architecture()
	table()
	bake()
	decorate()
	spawn_dust()
	chapter(0)
	station("hall",0.,true,true)
	
func lamp(x:float,y:float,z:float,hanging:bool)->void:
	var pos:=Vector3(x,y,z)
	if hanging:
		wheel(pos+Vector3.UP*3.1,.07,5.6,COPPER,METAL)
	else:
		wheel(pos+Vector3.DOWN*.77,.82,.21,BEAM,WOOD)
		wheel(pos+Vector3.DOWN*.66,.63,.1,GOLD,METAL)
		wheel(pos+Vector3.DOWN*.5,.35,.29,BRASS,METAL)
	wheel(pos,.78,.85,"ffdd73",LIT,Vector3.ZERO,8)
	for sgn in [-1,1]:
		wheel(pos+Vector3.UP*sgn*.45,.96,.095,BRASS,METAL,Vector3.ZERO,8)
		wheel(pos+Vector3.UP*sgn*.54,.76,.105,BEAM,WOOD,Vector3.ZERO,8)
	for i in 8:
		var a:=i*PI/4.
		wheel(pos+Vector3(.39*cos(a),0,.39*sin(a)),.046,.92,COPPER,METAL,Vector3.ZERO,6)
	piece("p8",pos+Vector3.UP*.69,Vector3(1.04,.38,1.04),COPPER,METAL)
	jewel(pos+Vector3.UP*.90,.17,LIGHT,METAL)
	lamps.append(halo(pos,4.35,"ffac38",.78))
	var point:=OmniLight3D.new()
	add_child(point)
	lamps20.append(point)
	point.position=pos+Vector3(0,-.51,.22)
	point.light_color=Color("ff993f")
	point.light_energy=3.35
	point.omni_range=5.1

func stack_chips(x:float,z:float,h:int,clr:String,y:=0.)->void:
	wheel(Vector3(x,y+.005,z),.87,.018,"102921",0)
	for i in h:
		var pt:=Vector3(x+.025*sin(i*.8),y+.061+i*.113,z+.025*cos(i*1.7))
		wheel(pt,.74,.114,clr,0)
		wheel(pt,.746,.028,BONE,0)
	var pos:=Vector3(x+.025*sin(h-1),y+h*.113+.009,z)
	wheel(pos,.56,.018,LIGHT,METAL)
	wheel(pos+Vector3.UP*.01,.47,.018,clr,FLAT)
	wheel(pos+Vector3.UP*.02,.27,.016,BONE,0,Vector3.ZERO,4)

func shelf_unit(center:Vector3,angle:float,lacquer:String)->void:
	var spin:=Basis(Vector3.UP,angle)
	var rot:=Vector3.UP*angle
	for i in 15:
		box(center+spin*Vector3((i-7)*.67,2.4,-.54),Vector3(.65,9.,.35),BEAM if i%2 else "603226",WOOD,rot)
	for side in [-1,1]:
		var base:=center+spin*Vector3(side*5.,2.8,.0)
		box(base,Vector3(.55,9.3,1.26),OAK,WOOD,rot)
		box(base+spin*Vector3(0,0,.65),Vector3(.1,9.2,.06),BRASS,METAL,rot)
	for j in 4:
		var base:=center+spin*Vector3(0,j*2.35-.74,0)
		box(base,Vector3(10.7,.34,1.44),OAK,WOOD,rot)
		box(base+spin*Vector3(0,.1,.76),Vector3(10.5,.068,.07),BRASS,METAL,rot)
		for i in 9:
			var spot:=base+spin*Vector3((i-4)*1.12,-.055,.74)
			box(spot,Vector3(.17,.17,.07),LIGHT,METAL,Vector3(0,angle,.785))
		for k in 5:
			var pt:=base+spin*Vector3((k-2)*1.82,.18,.11)
			var style:=(k+2*j+int(absf(angle)*4.))%4
			if style==0 or style==3:
				for i in 4:
					var h:=1.05+.19*((i+j+k)%4)
					var tint:String=[lacquer,"174c51","88362d","393361"][(i+j)%4]
					var spine:=pt+spin*Vector3((i-1.5)*.37,h*.5,.0)
					box(spine,Vector3(.34,h,.69),tint,0,rot)
					for side in [-1,1]:
						box(spine+spin*Vector3(0,side*(h*.5-.24),.354),Vector3(.31,.062,.032),BRASS,METAL,rot)
			elif style==1:
				var tint:String=[GREEN,"66458f",BLUE][(j+k)%3]
				jewel(pt+Vector3.UP*.59,1.1,tint,METAL)
				wheel(pt+Vector3.UP*1.23,.42,.49,tint,METAL)
				wheel(pt+Vector3.UP*1.48,.54,.11,BRASS,METAL)
				wheel(pt+Vector3.UP*1.61,.39,.2,OAK,WOOD)
				box(pt+spin*Vector3(0,.61,.55),Vector3(.39,.39,.05),LIGHT,METAL,Vector3(0,angle,.785))
			else:
				wheel(pt+Vector3.UP*.15,1.3,.29,BEAM,WOOD)
				wheel(pt+Vector3.UP*.32,1.12,.08,BRASS,METAL)
				piece("p6",pt+Vector3.UP*1.15,Vector3(1.07,1.05,1.07),lacquer,METAL)
				piece("p6",pt+Vector3.UP*.55,Vector3(1.07,.4,1.07),BRASS,METAL,Vector3(PI,0,0))
				jewel(pt+Vector3.UP*1.62,.24,LIGHT,LIT)

func rose(pos:Vector3,rad:float)->void:
	wheel(pos,2.23*rad,.34,BEAM,WOOD,FRONT,48)
	wheel(pos+Vector3.BACK*.2,2.14*rad,.14,BRASS,METAL,FRONT,48)
	wheel(pos+Vector3.BACK*.3,2.06*rad,.18,DARK,FLAT,FRONT,48)
	wheel(pos+Vector3.BACK*.4,2.*rad,.04,BLUE,GLASS,FRONT,48)
	for i in 24:
		var a:=TAU*i/24.
		var dir:=Vector3(-sin(a),cos(a),0)
		var rot:=Vector3(0,0,a)
		box(pos+dir*rad*.55+Vector3.BACK*.46,Vector3(.066,rad*.93,.09),BEAM,WOOD,rot)
		if i%2==0:
			box(pos+dir*rad*.73+Vector3.BACK*.54,Vector3(.13*rad,.13*rad,.10),BRASS,METAL,rot+Vector3.BACK*.785)
			jewel(pos+dir*rad*.73+Vector3.BACK*.61,.145,LIGHT,LIT)
	wheel(pos+Vector3.BACK*.53,rad,.11,BRASS,METAL,FRONT)
	wheel(pos+Vector3.BACK*.62,.89*rad,.12,"104656",0,FRONT)
	for i in 8:
		var a:=PI*i/4.
		piece("p4",pos+Vector3(-sin(a),cos(a),0)*rad*.31+Vector3.BACK*.76,Vector3(rad*.18,rad*(.58 if i%2==0 else .34),.17),LIGHT,METAL,Vector3(0,0,a))
	wheel(pos+Vector3.BACK*.79,.42*rad,.17,BRASS,METAL,FRONT,12)
	wheel(pos+Vector3.BACK*.91,.31*rad,.1,GEM,LIT,FRONT,12)
	halo(pos+Vector3.BACK,rad*1.7,GEM,.4)

func architecture()->void:
	box(Vector3(0,-2.61,0),Vector3(33,.3,36),"392526",WOOD)
	box(Vector3(0,4.,-10.9),Vector3(32,16,.32),"173034",WALL)
	for side in [-1,1]:
		var x:float=side
		box(Vector3(x*13.,4.,0),Vector3(.3,16.,30.),"173034",WALL)
		shelf_unit(Vector3(x*11.87,0,1.5*x),-x*PI/2,BLUE if side>0 else RED)
		for j in 3:
			var pos:=Vector3(x*(5.72+3.26*j),3.7,-10.51)
			box(pos,Vector3(.44,14.4,.53),OAK,WOOD)
			box(pos+Vector3.BACK*.3,Vector3(.074,14.1,.06),BRASS,METAL)
			if j==2:continue
			box(pos+Vector3(x*1.65,.0,0),Vector3(2.82,10.5,.19),BLUE,GLASS)
			for k in 4:
				box(pos+Vector3(x*(.53+.747*k),.0,.22),Vector3(.09,10.6,.15),DARK)
			for k in 7:
				box(pos+Vector3(x*1.65,1.53*(k-3),.24),Vector3(3.21,.09,.16),DARK)
		for k in 3:
			box(Vector3(x*12.7,1.+k*3.17,.0),Vector3(.5,.2,28.),BRASS,METAL)
		lamp(x*6.28,5.37,-6.8,true)
		lamp(x*9.86,3.64,-3.87,true)
		lamp(x*9.86,3.64,6.78,true)
	shelf_unit(Vector3(0,0,-9.6),0.,GREEN)
	rose(Vector3(0,6.45,-8.46),3.4)
	for k in 3:
		box(Vector3(0,10.8+k*.39,-9.85),Vector3(29.,.25,.78),BRASS if k==1 else BEAM,WOOD)

func table()->void:
	box(Vector3(0,-.86,0),Vector3(17.6,1.5,9.8),BEAM,WOOD)
	box(Vector3(0,-.37,0),Vector3(17.77,.12,9.97),BRASS,METAL)
	box(Vector3(0,-.126,0),Vector3(17.9,.18,10.12),OAK,WOOD)
	box(Vector3(0,-.048,0),Vector3(14.2,.094,6.03),"196455",FELT)
	for sign_ in [-1,1]:
		var x:=float(sign_)
		for part in [[.64,.15,OAK,WOOD],[.46,.22,BEAM,WOOD],[.26,.25,COPPER,METAL],[.19,.28,OAK,WOOD]]:
			box(Vector3(x*7.34,.012,0),Vector3(part[0],part[1],6.78),part[2],part[3])
			box(Vector3(0,.012,x*3.28),Vector3(14.75,part[1],part[0]),part[2],part[3])
		for j in 11:
			wheel(Vector3((j-5)*1.31,.166,3.28*x),.106,.054,BRASS,METAL,Vector3.ZERO,8)
		for j in 2:
			var pt:=Vector3(7.31*x,.19,3.25*(-1 if j==0 else 1))
			box(pt,Vector3(.77,.15,.78),BRASS,METAL)
			wheel(pt+Vector3.UP*.115,.54,.096,BEAM,WOOD,Vector3.ZERO,8)
			wheel(pt+Vector3.UP*.19,.39,.079,GEM,METAL,Vector3.ZERO,4)
		lamp(7.95*x,.86,-4.18,false)
		for j in 4:
			stack_chips(x*(5.68+.88*(j%2)),-4.05-.57*int(j/2.),[4,9,7,3][j],[RED,DARK,BRASS,GREEN][j])
	for j in 12:
		box(Vector3((j-5.5)*1.45,-.99,4.96),Vector3(.56,.56,.16),COPPER,METAL,Vector3(0,0,.785))
		box(Vector3((j-5.5)*1.45,-.99,5.06),Vector3(.33,.33,.06),DARK,FLAT,Vector3(0,0,.785))
	for j in 4:
		stack_chips(-8.1,-2.13+j*.97,3+2*j,[DARK,RED,GREEN,BRASS][j])

func decorate()->void:
	var die_mesh:=primitive("rounded")
	for i in 5:
		var obj:=MeshInstance3D.new()
		obj.mesh=die_mesh
		var shader:=ShaderMaterial.new()
		shader.shader=IVORY
		shader.set_shader_parameter("enamel",Color([BONE,"ffb992",BONE,"7bdecd",BONE][i]))
		obj.material_override=shader
		display_root.add_child(obj)
		var pos:Vector3=[Vector3(-3.2,.69,1.14),Vector3(-1.54,.59,1.84),Vector3(.1,.6,1.23),Vector3(2.16,.65,.82),Vector3(3.43,.57,1.87)][i]
		var rot:=Basis(Vector3.UP,[.45,-.66,.25,-.61,.64][i])*Basis(Vector3.RIGHT,PI*.5*[0,2,1,-1,2][i])
		obj.transform=Transform3D(rot.scaled(Vector3.ONE*pos.y*2.),pos)
	for side in [-1,1]:
		for i in 3:
			var token:=wheel(Vector3(side*(4.+.81*(i%2)),.07,-1.7+.48*i),.71,.12,BRASS,METAL,Vector3.ZERO,24,display_root)
			for j in 3+i*2:
				wheel(Vector3(0,j*1.03+1.,0),1.,1.,RED if i%2 else GREEN,0,Vector3.ZERO,16,token)
				wheel(Vector3(0,j*1.03+1.,0),1.01,.22,LIGHT,METAL,Vector3.ZERO,16,token)
	set_cast(["boss1"])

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
