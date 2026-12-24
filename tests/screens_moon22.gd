extends "res://tests/screens15.gd"

func shot(id:String)->void:
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.tools/moon_"+id+".png")

func _initialize()->void:
	if "--qa" not in OS.get_cmdline_user_args():quit(1);return
	await process_frame
	ui=load("res://scenes/main.tscn").instantiate()
	root.add_child(ui)
	Save.prefix="user://qa22_moon_"
	ui.prefs.merge({"lang":0,"speed":0,"music":0,"sound":0,"scale":1.,"look":0,"tray3d":true,"reduced":false},true)
	ui.toss.rng.seed=177
	var r:=game(7,"pack",[8,22,44,37,97])
	r.s.uses=[[1,0],[2,0]]
	r.s.owned=r.s.active.duplicate()
	r.roll(false,[1,1,2,3,5])
	r.toggle(0)
	r.toggle(1)
	ui.launch(r)
	var before:=r.s.duplicate(true)
	await shot("pair")
	verify(ui.moon_table() and ui.hall.moon and ui.hall.cast.size()==2,"live battle")
	verify(r.s==before,"no mutation")
	verify(ui.radio.tries==r.s.tries and ui.radio.bolts==r.s.bolts,"radio resources")
	await click(Vector2(1811,942))
	verify(ui.court_menu.visible,"quick links")
	for link in ui.court_menu.get_children():
		if link.has_meta("court_link"):
			verify(link.text!="" and link.get_theme_color("font_color").get_luminance()>.5,"readable link "+link.name)
	await shot("links")
	await key(KEY_DOWN)
	await key(KEY_ENTER)
	verify(ui.page=="dice","menu keyboard navigation")
	await key(KEY_ESCAPE)
	await click(Vector2(1811,942))
	await click(ui.court_menu.get_node("combos").get_rect().get_center())
	verify(ui.page=="combos","menu pointer navigation")
	await key(KEY_ESCAPE)
	await click(Vector2(1811,942))
	await key(KEY_ESCAPE)
	verify(ui.page=="round" and not ui.court_menu.visible and r.s==before,"close without changing run")
	await click(Vector2(1182,225))
	verify(r.s.fight.pick==1,"select guard")
	await shot("guard")
	await click(ui.item_nodes["r8"].get_rect().get_center())
	verify(ui.page=="relic" and ui.selected=="r8","relic selection")
	await key(KEY_ESCAPE)
	await click(ui.item_nodes["u1"].get_rect().get_center())
	verify(ui.page=="consume" and ui.index==0,"potion selection")
	await key(KEY_ESCAPE)
	await key(KEY_UP)
	verify(ui.page=="shelf10","shelf")
	await key(KEY_DOWN)
	verify(ui.page=="round" and ui.moon_table() and r.s.fight.pick==1,"back from shelf")
	await key(KEY_1)
	verify(r.s.held==2,"hold toggle")
	ui.last_action=-1000
	ui.dispatch("bank")
	await key(KEY_TAB)
	while ui.busy:await process_frame
	await shot("start")
	await key(KEY_L)
	await key(KEY_ESCAPE)
	verify(ui.page=="round" and ui.hall.moon,"return")
	var boss:=game(5,"boss")
	boss.roll(false,[5,5,5,2,4])
	ui.launch(boss)
	await shot("boss")
	var full:=game(20,"boss",[114,115,118,121,123,128,130])
	full.s.slots=7
	full.s.reserve=[2,3,4]
	full.s.owned=full.s.active+full.s.reserve
	full.s.series=3
	full.s.defer=12345.
	full.s.elements22=["mint22","shade22"]
	full.roll(false,[0,0,0,0,0])
	full.toggle(0)
	ui.prefs.scale=1.15
	ui.launch(full)
	ui.notice.hide()
	await shot("full")
	verify(ui.item_nodes.has("r130") and ui.item_nodes.has("r4"),"all slots and reserve")
	var prior:=full.s.duplicate(true)
	await click(Vector2(1279,230))
	verify(full.s==prior,"no enemy die controls")
	ui.prefs.scale=1.
	var normal:=game(8,"fight")
	normal.roll(false,[0,1,2,3,4])
	ui.launch(normal)
	await shot("solo")
	ui.prefs.tray3d=false
	ui.prefs.lang=1
	ui.prefs.scale=1.15
	ui.render()
	await shot("flat")
	verify(ui.portraits[0].visible and ui.tray_image==null,"flat")
	print("Moon22 ",checks," checks, ",bad," failures")
	ui.queue_free()
	await process_frame
	await process_frame
	quit(int(bad>0))
