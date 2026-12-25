extends "res://tests/screens15.gd"

func snap(name:String)->void:
	await process_frame
	if DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.tools/seventeen_"+name+".png")

func marked()->int:
	for child in ui.layer.get_children():
		if child.has_meta("effect17"):return child.get_meta("die")
	return -1

func gate()->Run:
	var r:=Run.new("GATE")
	r.s.stage=5
	r.s.seals[5]=["oracle17","winter17"]
	ui.launch(r)
	ui.notice.hide()
	return r

func live_route()->void:
	ui.to_menu()
	ui.prefs.reduced=true
	ui.prefs.tray3d=true
	# This historical route fixture depends on the original difficulty curve.
	ui.launch(Run.new("ICE125",0))
	await key(KEY_3)
	await key(KEY_ENTER)
	await key(KEY_2)
	verify(ui.s.active==[64],"starting cache")
	ui.dispatch("advance")
	for step in [2,3,4]:
		await key(KEY_4 if step==4 else KEY_3)
		await key(KEY_ENTER)
		verify(ui.page=="round" and ui.s.stage==step,"real encounter")
		for action in ([KEY_SPACE,KEY_1,KEY_SPACE,KEY_SPACE,KEY_ENTER,KEY_SPACE,KEY_ENTER] if step==4 else [KEY_SPACE,KEY_ENTER]):
			await create_timer(.14).timeout
			await key(action)
		verify(ui.page=="reward","normal rolls at stage %d"%step)
		for i in 8:
			if ui.page=="map":break
			ui.dispatch("advance")
	verify(ui.s.stage==5 and ui.s.seals.get(5,[])==["oracle17","winter17"],"both seals without overrides")
	await key(KEY_S)
	await key(KEY_S)
	ui.notice.hide()
	await snap("route")
	await key(KEY_ENTER)
	verify(ui.page=="round" and ui.s.route.art=="winter17","secret via normal route")

func ascent_dossier()->void:
	var r:=Run.new("ASCENT-DOSSIER",9)
	r.s.stage=10
	ui.launch(r)
	ui.prefs.lang=1
	ui.dispatch("book17")
	verify(ui.page=="book17" and ui.guide_id=="boss2","advanced boss dossier")
	var rule_text:bool=ui.layer.get_children().any(func(node):return node is Label and "different hand" in node.text)
	verify(rule_text,"dossier explains shield counterplay")
	await snap("ascent_guide")

func _initialize()->void:
	await process_frame
	if "--qa" not in OS.get_cmdline_user_args():quit(1);return
	ui=load("res://scenes/main.tscn").instantiate()
	root.add_child(ui)
	Save.prefix="user://qa17_gate_"
	ui.prefs.merge({"lang":0,"speed":0,"sound":0,"music":0,"tray3d":true,"reduced":false,"scale":1.,"look":0,"particles":true},true)
	var r:=gate()
	var before:=r.s.duplicate(true)
	await key(KEY_S)
	verify(ui.gate_node().art=="oracle17","S selects hidden")
	await key(KEY_R)
	verify(ui.gate_node().art=="raven14","R switches to rival")
	await key(KEY_R)
	verify(ui.gate_node().art=="boss1","R returns to normal")
	await key(KEY_S)
	await key(KEY_S)
	verify(ui.gate_node().art=="winter17" and r.s==before,"no writes during selection")
	await snap("gate")
	await key(KEY_D)
	verify(ui.page=="book17" and ui.guide_id=="winter17","dossier")
	await snap("guide")
	await key(KEY_ESCAPE)
	verify(ui.gate_node().art=="winter17" and r.s==before,"return to gate")
	await key(KEY_ENTER)
	verify(r.s.route.art=="winter17" and ui.page=="round","confirmed")
	r.roll(false,[1,1,2,3,5])
	r.s.defer=440.
	ui.render()
	await create_timer(.41).timeout
	await snap("preview")
	var forecast:=r.forecast()
	verify(forecast.effect=="ice17","counter")
	ui.last_action=-1000
	ui.dispatch("bank")
	verify(ui.busy and r.s.fight.effect=="ice17","commit then animate")
	await create_timer(.31).timeout
	await snap("cast")
	await key(KEY_TAB)
	await create_timer(.13).timeout
	verify(not ui.busy and r.s.stats.counters.ice17==1 and not r.s.values,"skip once")
	verify(Save.read("run.dat").fight==r.s.fight,"save effect")
	r.roll(false,[1,1,2,3,5])
	ui.render()
	await process_frame
	verify(marked()==forecast.marked,"marker on die")
	await key(KEY_1+forecast.marked)
	verify(r.s.held==(1<<forecast.marked) and r.iced(forecast.marked),"frozen die stays held")
	ui.notice.hide()
	await snap("frost")
	await click(Vector2(720,225))
	verify(ui.page=="book17","book in combat")
	await key(KEY_D)
	verify(ui.page=="round" and r.iced(forecast.marked),"back in combat")
	ui.prefs.lang=1
	ui.prefs.scale=1.15
	r=gate()
	await click(Vector2(1160,640))
	verify(ui.gate_node().art=="oracle17","mouse selection")
	await snap("gate_en")
	await key(KEY_D)
	await snap("guide_en")
	await key(KEY_ESCAPE)
	await key(KEY_ENTER)
	verify(r.s.route.art=="oracle17","oracle")
	r.roll(false,[1,1,2,3,5])
	r.s.defer=440.
	ui.render()
	ui.last_action=-1000
	ui.dispatch("bank")
	await create_timer(.68).timeout
	verify(not ui.busy and r.s.fight.effect=="ice17","oracle frost")
	r.s.bolts=2
	r.roll(false,[1,1,2,3,5])
	ui.render()
	await snap("frost_en")
	verify(not r.forecast().loss and marked()==r.s.fight.marked,"single frozen die")
	ui.prefs.tray3d=false
	ui.prefs.lang=0
	ui.prefs.scale=1.
	ui.render()
	await snap("frost_flat")
	r.s.defer=3000.
	ui.render()
	ui.last_action=-1000
	ui.dispatch("bank")
	await create_timer(.68).timeout
	verify(ui.page=="reward" and r.s.charge19==1 and not r.s.fight.effect,"defeat animation")
	ui.prefs.reduced=true
	r=gate()
	await key(KEY_S)
	await key(KEY_ENTER)
	r.roll(false,[1,1,2,3,5])
	ui.render()
	ui.last_action=-1000
	ui.dispatch("bank")
	verify(not ui.busy and r.iced(r.s.fight.marked),"instant")
	await live_route()
	await ascent_dossier()
	print("Screens17 ",checks," checks, ",bad," failures")
	ui.queue_free()
	await process_frame
	quit(int(bad>0))
