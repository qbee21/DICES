extends "res://tests/screens15.gd"

func _initialize()->void:
	if "--qa" not in OS.get_cmdline_user_args():quit(1);return
	await process_frame
	ui=load("res://scenes/main.tscn").instantiate()
	root.add_child(ui)
	Save.prefix="user://qa22_elements_"
	ui.restored={}
	ui.prefs.merge({"lang":0,"speed":0,"music":0,"sound":0,"scale":1.,"look":0,"tray3d":true,"reduced":false,"particles":true,"flash":true},true)
	ui.dispatch("new")
	await process_frame
	await click(Vector2(830,310))
	verify(ui.page=="elements22","picker")
	await key(KEY_3)
	await key(KEY_4)
	await snap("elements22")
	await key(KEY_ENTER)
	verify(ui.page=="new" and ui.loadout22.size()==2,"selection")
	await snap("new22")
	ui.seed_text="ELEMENTS"
	ui.dispatch("start")
	verify(ui.s.elements22==["storm22","venom22"],"start")
	ui.s.stage=7
	for node in ui.s.map[6]:
		if node.type=="pack":
			ui.r.begin_fight19(node)
			break
	ui.r.roll(false,[1,1,2,3,5])
	ui.launch(ui.r)
	var base_light:float=ui.hall.key_light.light_energy
	ui.s.series=5
	ui.render()
	await create_timer(.48).timeout
	await snap("power22")
	verify(ui.hall.key_light.light_energy>base_light and ui.r.forecast().elements22.bonus==65,"lit")
	ui.last_action=-1000
	ui.dispatch("bank")
	verify(ui.busy and find_strike().kind==Strike.Kind.ARC,"arc")
	await key(KEY_TAB)
	while ui.busy:await process_frame
	verify(is_equal_approx(ui.hall.key_light.light_energy,base_light) and not ui.s.series,"reset")
	var rec:Dictionary=ui.summary(ui.s)
	verify(rec.elements22==ui.s.elements22,"history")
	ui.to_menu()
	ui.dispatch("new")
	ui.dispatch("mode",1)
	ui.dispatch("elements22")
	verify(ui.page=="new" and ui.loadout22.is_empty(),"daily blocked")
	ui.prefs.lang=1
	ui.prefs.scale=1.15
	ui.dispatch("mode",0)
	ui.dispatch("elements22")
	await key(KEY_5)
	await key(KEY_6)
	await snap("dark22")
	print("ScreensElements22 ",checks," checks, ",bad," failures")
	ui.queue_free()
	await process_frame
	quit(int(bad>0))
