extends "res://tests/screens15.gd"

func _initialize()->void:
	await process_frame
	if "--qa" not in OS.get_cmdline_user_args():quit(1);return
	ui=load("res://scenes/main.tscn").instantiate()
	root.add_child(ui)
	Save.prefix="user://qa17_scatter_"
	ui.prefs.merge({"lang":0,"speed":0,"sound":12,"music":0,"master":50,"tray3d":true,"reduced":false},true)
	ui.launch(game(5,"boss"))
	ui.to_menu()
	var previous:=Save.read("run.dat")
	verify(not previous.is_empty(),"active save before lesson")
	ui.toss.rng.seed=12468
	ui.dispatch("learn")
	verify(ui.moon_table() and ui.radio!=null and ui.opening_cup!=null,"tutorial court")
	await snap("lesson0")
	ui.last_action=-1000
	await key(KEY_SPACE)
	while ui.busy:await process_frame
	verify(ui.r.choosing() and ui.tutorial==1,"tutorial roll")
	await snap("lesson1")
	await click(ui.toss.centers[0])
	await key(KEY_2)
	verify(ui.tutorial==2 and ui.s.held==3,"tutorial mouse and hotkey")
	for action in ["roll","hot","bank"]:
		ui.last_action=-1000
		ui.dispatch(action)
		while ui.busy:await process_frame
		await snap("lesson"+str(ui.tutorial))
	verify(ui.tutorial==5 and ui.page=="round" and ui.s.bank>0 and ui.s.fight.hp[0]<ui.s.target,"tutorial strike")
	ui.dispatch("tut")
	ui.dispatch("court_menu")
	verify(ui.court_menu.visible,"tutorial menu")
	ui.dispatch("combos")
	ui.back()
	verify(ui.tutorial==6 and ui.page=="round","reference returns to tutorial")
	ui.dispatch("tut")
	ui.dispatch("tut")
	verify(ui.tutorial==-1 and ui.page=="menu","tutorial finished")
	verify(Save.read("run.dat")==previous and ui.restored.key==previous.key,"lesson preserves active save")
	ui.prefs.lang=1
	ui.dispatch("learn")
	ui.back()
	ui.dispatch("continue")
	verify(ui.s.key==previous.key and ui.s.phase==previous.phase,"continue after exiting English lesson")
	await process_frame
	ui.to_menu()
	await process_frame
	ui.prefs.lang=0
	var normal:=game(5,"boss")
	normal.roll(false,[5,0,3,5,4])
	ui.launch(normal)
	await create_timer(.38).timeout
	await snap("spread")
	var old:Dictionary=ui.s.duplicate(true)
	var places:Array=ui.toss.centers.duplicate()
	for i in 5:
		var pos:Vector2=ui.tray_view.get_camera_3d().unproject_position(ui.tray.bodies[i].position)+ui.tray.ORIGIN
		verify(pos.distance_to(places[i])<1.,"projected center")
		await click(places[i])
		verify(ui.s.held==1<<i,"select at current location")
		await key(KEY_1+i)
		verify(ui.s.held==0,"hotkey corresponds to badge")
	await key(KEY_UP)
	await key(KEY_DOWN)
	await key(KEY_RIGHT)
	await key(KEY_ESCAPE)
	verify(ui.s.streams==old.streams and ui.toss.centers==places,"stable through navigation")
	await key(KEY_2)
	await key(KEY_5)
	await create_timer(.26).timeout
	await snap("held")
	for die in ui.s.dice:die.faces.fill(1)
	ui.last_action=-1000
	await key(KEY_SPACE)
	verify(ui.busy and ui.sounds.current_throw!=null,"sound dispatched")
	await create_timer(.085).timeout
	await snap("flying")
	await key(KEY_TAB)
	await process_frame
	await create_timer(.06).timeout
	verify(not ui.busy and ui.sounds.current_throw==null,"skip clears roll")
	verify(ui.toss.centers[1]==places[1] and ui.toss.centers[4]==places[4] and ui.s.locked==18,"locks")
	verify(ui.toss.centers[0]!=places[0] and ui.toss.contacts.size()==9,"only free dice roll")
	await snap("locked")
	ui.prefs.tray3d=false
	ui.prefs.lang=1
	ui.prefs.speed=1
	ui.render()
	ui.last_action=-1000
	await key(KEY_SPACE)
	await create_timer(.33).timeout
	verify(ui.tray_image==null and not ui.busy and ui.die_nodes[0].visible,"flat throw")
	await snap("flat")
	ui.prefs.reduced=true
	ui.prefs.tray3d=true
	ui.launch(game(5,"boss"))
	ui.last_action=-1000
	await key(KEY_SPACE)
	verify(not ui.busy and ui.tray.idle and ui.s.stats.rolls==1,"instant")
	var spot:Array=ui.toss.centers.duplicate()
	ui.render()
	verify(spot==ui.toss.centers,"instant stable")
	var prev:int=ui.sounds.coin
	for j in 3:
		ui.sounds.play("buy")
		verify(prev!=ui.sounds.coin,"different coins")
		prev=ui.sounds.coin
		await create_timer(.22).timeout
	ui.prefs.sound=0
	var last:int=ui.sounds.cursor
	ui.sounds.play("buy")
	ui.sounds.roll(ui.toss.contacts,.52)
	verify(ui.sounds.cursor==last,"mute")
	print("Screens151 ",checks," checks, ",bad," failures")
	ui.queue_free()
	await process_frame
	quit(1 if bad else 0)

func snap(name:String)->void:
	await process_frame
	if DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.tools/scatter_"+name+".png")
