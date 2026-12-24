extends "res://tests/screens15.gd"

func _initialize()->void:
	if "--qa" not in OS.get_cmdline_user_args():quit(1);return
	await process_frame
	ui=load("res://scenes/main.tscn").instantiate()
	root.add_child(ui)
	Save.prefix="user://qa_block_"
	ui.prefs.merge({"lang":0,"speed":0,"music":0,"sound":0,"scale":1.,"look":0,"tray3d":true,"reduced":false},true)
	ui.render()
	await snap("block_menu")
	verify(root.title=="BLOCK ROLLERS","window title")
	for id in ui.Block.PEOPLE:
		var frame:AtlasTexture=ui.icon_texture(id)
		verify(frame and frame.atlas and frame.get_width()>300,id)
	for id in Run.D.items:
		verify(ui.icon_texture(id)!=null,id)
	for lang in 2:
		ui.prefs.lang=lang
		ui.prefs.scale=1.2
		for id in Run.D.items:
			ui.show_tip(ui.buttons[0],ui.card_help(id))
			verify(ui.tiptext.get_visible_line_count()==ui.tiptext.get_line_count(),"card "+id+" lang "+str(lang))
			ui.show_tip(ui.buttons[0],ui.info(id))
			verify(ui.tiptext.get_visible_line_count()==ui.tiptext.get_line_count(),"gear "+id+" lang "+str(lang))
	ui.prefs.lang=0
	ui.prefs.scale=1.
	for length in [8,20]:
		var seen:={}
		for stage in range(1,length+1):
			var area:int=ui.Block.district(stage,length)
			seen[area]=true
			verify(ui.Block.skyline(area).get_width()>=1280,"backdrop")
		verify(seen.keys()==range(8),"all neighborhoods")
	ui.toss.rng.seed=177
	var r:=game(5,"boss",[8,22,44,37,97])
	r.s.owned=r.s.active.duplicate()
	r.roll(false,[1,1,2,2,5])
	ui.launch(r)
	var before:=r.s.duplicate(true)
	ui.notice.hide()
	await snap("block_table")
	ui.talk.show_event(ui,"second")
	await create_timer(.20).timeout
	await snap("block_talk")
	verify(before==r.s,"showing crowd keeps run intact")
	ui.prefs.tray3d=false
	ui.render()
	await snap("block_flat")
	ui.prefs.tray3d=true
	ui.go("hall")
	ui.end_pan()
	await snap("block_hall")
	ui.back()
	r=game(3,"fight")
	Run.M.generate(r.s)
	ui.launch(r)
	await snap("block_shop")
	var seller=ui.layer.get_children().filter(func(n):return n.has_meta("shop_line")).front()
	ui.talk.purchase(ui,5)
	verify(not seller.visible,"single shop speaker")
	ui.render()
	verify(ui.layer.get_children().any(func(n):return n.has_meta("shop_line") and n.visible),"vendor restored")
	ui.dispatch("claim",0)
	await snap("block_offer")
	ui.back()
	for phase in ["lost","victory"]:
		ui.s.phase=phase
		ui.s.bank=ui.s.target if phase=="victory" else 0.
		ui.page=phase
		ui.render()
		await snap("block_"+phase)
	ui.prefs.lang=1
	ui.launch(Run.new("THE BLOCK"))
	await snap("block_map")
	ui.to_menu()
	ui.dispatch("new")
	await snap("block_start")
	ui.to_menu()
	ui.go("options")
	await snap("block_settings")
	ui.queue_free()
	await process_frame
	print("screens_block ",checks," checks, ",bad," failures")
	quit(int(bad>0))
