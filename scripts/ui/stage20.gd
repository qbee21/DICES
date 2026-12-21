extends SubViewport

# Reuse the same models and a cropped viewport for close-ups. The board and its
# camera stay in place, so reducing motion or skipping has no effect on aiming.
const CORNER:=Vector2(374,50)
const AREA:=Vector2i(956,768)
const Pawn=preload("res://scripts/ui/figurine.gd")
var actors:Array[Pawn]=[]
var source:Node3D
const Finish=preload("res://scripts/ui/finish21.gd")
var breaks:Dictionary={}

func _ready()->void:
	size=AREA
	own_world_3d=true
	transparent_bg=true
	gui_disable_input=true
	msaa_3d=Viewport.MSAA_2X
	render_target_update_mode=UPDATE_DISABLED
	var camera:=Camera3D.new()
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=AREA.y
	camera.position=Vector3(0,0,1200)
	camera.far=2400.
	camera.environment=Environment.new()
	camera.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	camera.environment.ambient_light_color=Color("dfd6ed")
	camera.environment.ambient_light_energy=.55
	add_child(camera)
	camera.current=true
	for i in 2:
		var lamp:=DirectionalLight3D.new()
		lamp.rotation_degrees=Vector3(-38,-31,0) if not i else Vector3(12,134,0)
		lamp.light_color=Color("ffecca" if not i else "9cdfff")
		lamp.light_energy=.78 if not i else .94
		add_child(lamp)

func take(hall:Node3D)->void:
	release()
	source=hall
	for actor in hall.cast:
		actors.append(actor)
		actor.reparent(self,false)
		actor.visible=actor.alive
	hall.redraw()
	render_target_update_mode=UPDATE_ALWAYS

func release()->void:
	render_target_update_mode=UPDATE_DISABLED
	for burst in breaks.values():burst.reset()
	breaks.clear()
	for actor in actors:
		actor.reparent(source,false)
		actor.visible=true
		actor.recoil=0.
		actor.animate(0.,false)
	actors.clear()
	source=null

func pose(slot:int,point:Vector2,zoom:float,beat:float,role:Dictionary,heavy:bool,split:bool=false,excess:bool=false)->void:
	var pos:=point-CORNER-Vector2(AREA)*.5
	var yaw:=lerpf(-.08,.24 if slot==0 else -.24,zoom)
	var scale_factor:=lerpf(role.get("start_size",36.),role.size,zoom)
	var orientation:=Basis.from_euler(Vector3(-.12,yaw,0)).scaled(Vector3.ONE*scale_factor)
	var base:=Transform3D(orientation,Vector3(pos.x,-pos.y,0))
	var pawn:=actors[slot]
	if role.revived:
		var factor:=Finish.rise(beat,role.absent)
		pawn.visible=factor>.01
		scale_factor*=maxf(.01,factor)
		base.basis=Basis.from_euler(Vector3(-.12,yaw,0)).scaled(Vector3.ONE*scale_factor)
	var crack:float=role.time+.075
	if split and role.dead and beat>=crack:
		if not breaks.has(slot):
			pawn.perform20(base,crack,role.time,role.action,heavy,true,role.blocked,role.phase)
			# Keep the fracture's gravity in table space rather than on the tumbling actor.
			pawn.transform=base
			var burst:=Finish.new()
			burst.split(pawn,actors.size()>1,excess)
			breaks[slot]=burst
		breaks[slot].pose((beat-crack)/(1.-crack))
		return
	pawn.perform20(base,beat,role.time,role.action,heavy,role.dead,role.blocked,role.phase)
