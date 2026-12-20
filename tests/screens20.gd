extends "res://tests/screens15.gd"

func shot(id:String)->void:
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.tools/twenty_"+id+".png")

func _initialize()->void:
	await process_frame
	if "--qa" not in OS.get_cmdline_user_args():quit(1);return
	ui=load("res://scenes/main.tscn").instantiate()
	root.add_child(ui)
	Save.prefix="user://qa20_hall_"
	ui.prefs.merge({"lang":0,"speed":0,"music":0,"sound":0,"look":0,"scale":1.,"tray3d":true,"reduced":false,"particles":true},true)
	ui.render()
	await key(KEY_L)
	await create_timer(.48).timeout
	for i in 4:
		await key(KEY_1+i)
		verify(ui.hall.chapter20==i and ui.hall.cast_key=="boss"+str(i+1),"tour")
		verify(ui.hall.glass20.get_shader_parameter("season")==i,"glass")
		verify(ui.hall.lamps20.size()==8,"no duplicate lights")
		await shot(str(i))
		await key(KEY_1+i)
		verify(ui.hall.cast.size()==1,"single keeper")
	await key(KEY_ESCAPE)
	verify(ui.page=="menu" and ui.hall.chapter20==0,"reset tour")
	var r:=game(15,"boss")
	r.roll(false,[0,0,2,2,2])
	ui.launch(r)
	var copy:Dictionary=r.s.duplicate(true)
	verify(ui.hall.chapter20==2,"round color")
	await key(KEY_L)
	await key(KEY_4)
	await key(KEY_ESCAPE)
	verify(ui.hall.chapter20==2 and ui.hall.cast_key==r.s.route.art and copy==r.s,"restore encounter")
	ui.prefs.reduced=true
	ui.render()
	await process_frame
	verify(ui.hall.glass20.get_shader_parameter("time_light")==0. and not ui.hall.dust.visible,"reduced")
	ui.prefs.tray3d=false
	ui.render()
	verify(ui.hall_image==null and not ui.hall.is_processing(),"classic")
	print("Screens20 ",checks," checks, ",bad," failures")
	ui.queue_free()
	await process_frame
	quit(int(bad>0))
