extends "res://tests/rooms19.gd"
var ui

func key(code:int)->void:
	for pressed in [true,false]:
		var input:=InputEventKey.new()
		input.keycode=code
		input.pressed=pressed
		Input.parse_input_event(input)
		await process_frame
	await process_frame

func snap(title:String)->void:
	await process_frame
	if DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.tools/rooms19_"+title+".png")

func _initialize()->void:
	await process_frame
	if "--qa" not in OS.get_cmdline_user_args():quit(1);return
	ui=load("res://scenes/main.tscn").instantiate()
	root.add_child(ui)
	ui.Save.prefix="user://qa19_places_"
	ui.prefs.merge({"lang":0,"sound":0,"music":0,"speed":0,"scale":1.,"look":0},true)
	ui.launch(Run.new("SAMPLE"))
	var before:Dictionary=ui.s.duplicate(true)
	await key(KEY_B)
	check(ui.detour_lane19==0 and before==ui.s,"keyboard toggle")
	await snap("map")
	await key(KEY_ENTER)
	check(ui.s.route.room=="alchemist19","start with detour")
	for place in Places.PLACES19:
		var r:=trial(place)
		if place=="casino19":Run.M.give(r.s,4)
		ui.launch(r)
		ui.prefs.lang=0
		ui.prefs.scale=1.
		ui.render()
		await snap(place)
		ui.prefs.lang=1
		ui.prefs.scale=1.15
		ui.render()
		await snap(place+"_en")
		if place=="grandforge":continue
		if place=="casino19":
			await key(KEY_RIGHT)
			check(ui.sacrifice==4,"stake relic")
			await key(KEY_LEFT)
			check(ui.sacrifice==0,"stake chips")
		await key(KEY_1)
		if place=="arena19":
			check(ui.page=="round","wave")
			r.roll(false,[0,0,0,0,0])
			ui.render()
			ui.last_action=-1000
			ui.dispatch("bank")
			await create_timer(.76).timeout
			check(ui.page=="room" and ui.s.event.wave==1 and not ui.busy,"wave return")
		else:check(ui.s.event.done,"done "+place)
		await snap(place+"_done")
		await key(KEY_ENTER)
		check(ui.page=="map","leave "+place)
	ui.queue_free()
	await process_frame
	await process_frame
	print("Rooms UI19 ",checks," checks, ",bad," failures")
	quit(int(bad>0))
