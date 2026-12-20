extends SceneTree

const Art=preload("res://scripts/ui/die_art.gd")
const D=preload("res://scripts/core/data.gd")
var checks:=0
var bad:=0

func verify(ok:bool,msg:String)->void:
	checks+=1
	if not ok:
		bad+=1
		print("FAIL ",msg)

func _initialize()->void:
	if "--qa" not in OS.get_cmdline_user_args():quit(1);return
	var stage:=Node3D.new()
	root.add_child(stage)
	var camera:=Camera3D.new()
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=7.6
	camera.position=Vector3(0,0,9)
	camera.current=true
	stage.add_child(camera)
	var env:=Environment.new()
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("f9ebdb")
	env.ambient_light_energy=.37
	camera.environment=env
	for i in 2:
		var light:=DirectionalLight3D.new()
		light.rotation_degrees=Vector3(-56,-36,0) if not i else Vector3(-32,145,0)
		light.light_energy=.86 if not i else .37
		light.light_color=Color("fff6df") if not i else Color("94e5ff")
		stage.add_child(light)
	var bodies:Array[MeshInstance3D]=[]
	for i in 36:
		var body:=MeshInstance3D.new()
		stage.add_child(body)
		bodies.append(body)
		body.transform=Transform3D(Basis.from_euler(Vector3(.29,-.33,.1)),Vector3((i%9-4)*1.46,(1.5-floori(i/9.))*1.78,0))
		var die:Dictionary=D.die(i)
		die.trait_id=mini(25,i)
		if i>=26:
			die.trait_id=8
			die.etch[1]=i-24
		if i==0:die.etch[1]=1
		var vals:Array=die.faces.duplicate()
		vals[1]=1+i%6
		var before:=die.duplicate(true)
		for quality in 3:
			Art.decorate(body,die,vals,quality,false,true)
			var mat:ShaderMaterial=body.material_override
			verify(mat.get_shader_parameter("faces_a").y==vals[1],"present side")
			verify(mat.get_shader_parameter("etch_a").y==die.etch[1],"physical etching")
			verify(not mat.get_shader_parameter("motion"),"static mode")
			verify(mat.get_shader_parameter("reflections")==(quality>0),"reflections")
			verify(body.mesh.get_aabb().size.is_equal_approx(Vector3.ONE),"unit size")
			verify(die==before,"no mutation")
	if DisplayServer.get_name()!="headless":
		await process_frame
		await RenderingServer.frame_post_draw
		var img:=root.get_texture().get_image()
		img.save_png("res://.tools/dice_gallery18.png")
	print("DieArt ",checks," checks, ",bad," failures")
	stage.queue_free()
	await process_frame
	quit(int(bad>0))
