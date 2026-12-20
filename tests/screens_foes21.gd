extends SceneTree

const Pawn=preload("res://scripts/ui/figurine.gd")
const FOES={"mage21":"freeze21","brute21":"rage21","chemist21":"poison21","necro21":"revive21"}
var checks:=0
var bad:=0

func verify(ok:bool,what:String)->void:
	checks+=1
	if not ok:
		bad+=1
		print("FAIL ",what)

func pose_of(pawn:Pawn)->Array:
	var pose:=[pawn.transform]
	for part in pawn.eyes+pawn.fists:pose.append(part.transform)
	return pose

func _initialize()->void:
	if "--qa" not in OS.get_cmdline_user_args():quit(1);return
	await process_frame
	var stage:=Node3D.new()
	root.add_child(stage)
	var camera:=Camera3D.new()
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=13.7
	camera.position.z=12.
	camera.environment=Environment.new()
	camera.environment.background_mode=Environment.BG_COLOR
	camera.environment.background_color=Color("113838")
	camera.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	camera.environment.ambient_light_color=Color("dfd6ed")
	camera.environment.ambient_light_energy=.55
	stage.add_child(camera)
	camera.current=true
	for i in 2:
		var lamp:=DirectionalLight3D.new()
		lamp.rotation_degrees=Vector3(-38,-31,0) if not i else Vector3(12,134,0)
		lamp.light_color=Color("ffecca" if not i else "9cdfff")
		lamp.light_energy=.78 if not i else .94
		stage.add_child(lamp)
	var column:=-1.5
	for id in FOES:
		var x:=column*5.78
		column+=1.
		var texture:=load("res://assets/icons/"+id+".svg") as Texture2D
		verify(texture!=null and texture.get_size()==Vector2(256,256),id+" icon")
		var badge:=Sprite3D.new()
		badge.texture=texture
		badge.position=Vector3(x,5.17,0)
		stage.add_child(badge)
		for row in 2:
			var pawn:=Pawn.new()
			stage.add_child(pawn)
			pawn.neutral=Transform3D(Basis.from_euler(Vector3(-.12,-.08,0)),Vector3(x,.75-4.81*row,0))
			pawn.build(id)
			var rest:=pose_of(pawn)
			pawn.animate(.33,true)
			verify(rest!=pose_of(pawn),id+" idle")
			pawn.perform20(pawn.neutral,.77,.32,FOES[id],false,false,false,false)
			var reply:=pose_of(pawn)
			pawn.perform20(pawn.neutral,.77,.32,"interrupt21",false,false,false,false)
			verify(pose_of(pawn)!=reply,id+" interrupted")
			pawn.perform20(pawn.neutral,.77,.32,FOES[id],false,false,false,false)
			verify(pose_of(pawn)==reply,id+" repeatable")
			pawn.animate(0.,false)
			verify(pose_of(pawn)==rest,id+" reset on skip")
			if row:pawn.perform20(pawn.neutral,.77,.32,FOES[id],false,false,false,false)
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		var image:=root.get_texture().get_image()
		verify(image.save_png("res://.tools/foes21.png")==OK,"gallery")
	stage.queue_free()
	await process_frame
	print("ScreensFoes21 ",checks," checks, ",bad," failures")
	quit(int(bad>0))
