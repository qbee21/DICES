extends SceneTree

const FX=preload("res://scripts/ui/ambience23.gd")
var checks:=0
var bad:=0

func verify(ok:bool,case_name:String)->void:
	checks+=1
	if not ok:
		bad+=1
		print("FAIL ",case_name)

func _initialize()->void:
	if "--qa" not in OS.get_cmdline_user_args():quit(1);return
	await process_frame
	var prefs:={"reduced":false,"speed":0,"flash":true,"particles":true}
	var plate:=TextureRect.new()
	plate.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	plate.size=FX.SIZE
	root.add_child(plate)
	for id in FX.FIRES:
		plate.texture=load("res://assets/textures/"+id+".png")
		for mode in [{"reduced":true},{"speed":2}]:
			FX.attach(plate,prefs.merged(mode,true))
			verify(plate.get_child_count()==0,id+" disables animation")
		FX.attach(plate,prefs)
		FX.attach(plate,prefs)
		verify(plate.get_child_count()==1,id+" single overlay")
		var art:=plate.get_child(0) as FX.SceneLight
		verify(art.room==id and art.beat==1.,id+" no replay on redraw")
		for action in FX.REACTION:
			FX.react(plate,action)
			verify(art.beat==(0. if FX.REACTION[action]==id else 1.),id+" "+action)
			art._process(1.)
			verify(art.beat==1.,id+" reaction settles")
		if DisplayServer.get_name()!="headless":
			art.set_process(false)
			for phase in [0.,.26,.5,1.]:
				art.beat=phase
				art.time=1.+phase
				art.queue_redraw()
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png("res://.tools/"+id+"_light"+str(phase)+".png")
		art.free()
		FX.attach(plate,prefs.merged({"flash":false,"particles":false},true))
		if plate.get_child_count():
			art=plate.get_child(0)
			verify(not art.motes and not art.lights,id+" settings")
			art.free()
		else:verify(id in ["moon22","felt22"],id+" idle")
	plate.queue_free()
	await process_frame
	print("ambient23 ",checks," checks, ",bad," failures")
	quit(1 if bad else 0)
