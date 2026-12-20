extends "res://tests/screens15.gd"

func snap(name:String)->void:
	await process_frame
	if DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.tools/sixteen_"+name+".png")

func _initialize()->void:
	await process_frame
	if "--qa" not in OS.get_cmdline_user_args():quit(1);return
	ui=load("res://scenes/main.tscn").instantiate()
	root.add_child(ui)
	Save.prefix="user://qa17_store_"
	ui.prefs.merge({"lang":0,"speed":0,"sound":0,"music":0,"tray3d":true,"reduced":false,"scale":1.},true)
	var r:=game(5,"boss",[96,102,97])
	var s:=r.s
	s.owned=s.active.duplicate()
	s.chips=40
	s.levels[3]=3
	Run.M.generate(s)
	ui.launch(r)
	var before:=s.duplicate(true)
	ui.notice.hide()
	await snap("market")
	await key(KEY_J)
	await key(KEY_3)
	await create_timer(.39).timeout
	verify(ui.page=="orders" and ui.order_pick==2 and s==before,"order preview")
	await snap("order")
	await key(KEY_ESCAPE)
	verify(ui.page=="shop" and s==before,"back out")
	await click(Vector2(1022,74))
	await key(KEY_1)
	var deal:Dictionary=Run.M.order_board(s)[0]
	ui.prefs.lang=1
	ui.prefs.scale=1.15
	ui.render()
	await snap("order_en")
	await key(KEY_ENTER)
	await key(KEY_ENTER)
	verify(ui.page=="shop" and s.stats.orders==1 and s.chips==40-deal.price and deal.id in s.active,"order paid once")
	await key(KEY_J)
	verify(ui.page=="shop","one order per shop")
	ui.dispatch("links")
	for i in 6:await key(KEY_RIGHT)
	verify(ui.offset==25,"last synergy page")
	await snap("links_en")
	ui.prefs.lang=0
	ui.prefs.scale=1.
	await key(KEY_LEFT)
	await snap("links")
	verify(ui.offset==20,"fifth synergy page")
	await key(KEY_ESCAPE)
	r=game(20,"boss",[94,95,98,99,112])
	r.roll(false,[5,5,5,5,5])
	ui.launch(r)
	await create_timer(.35).timeout
	await snap("hot")
	var total:=r.hot_total()
	ui.last_action=-1000
	await key(KEY_H)
	await key(KEY_TAB)
	await create_timer(.12).timeout
	verify(not ui.busy and r.s.temp==total,"chain skip exactly once")
	if r.choosing():
		var wallet:int=r.s.chips-r.s.stats.earned
		ui.last_action=-1000
		await key(KEY_ENTER)
		await key(KEY_TAB)
		await create_timer(.14).timeout
		verify(r.s.chips-r.s.stats.earned==wallet-2,"idol charge")
	print("Screens16 ",checks," checks, ",bad," failures")
	ui.queue_free()
	await process_frame
	quit(int(bad>0))
