extends "res://tests/screens15.gd"

func shot(id:String)->void:
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.tools/practice_"+id+".png")

func hit(won:bool)->void:
	var plan:Dictionary=ui.s.duplicate(true)
	var prediction:Dictionary=ui.r.forecast()
	ui.last_action=-1000
	await key(KEY_ENTER)
	if ui.busy:
		verify(ui.layer.has_node("Clash") and ui.s.banks==1,"animated")
		await key(KEY_TAB)
	while ui.busy:await process_frame
	verify(ui.page=="practice20" and ui.s==plan and ui.r.choosing(),"restore plan")
	verify(ui.last20==prediction and (ui.lesson20 in ui.completed20)==won,"result "+str(ui.lesson20))

func _initialize()->void:
	await process_frame
	if "--qa" not in OS.get_cmdline_user_args():quit(1);return
	ui=load("res://scenes/main.tscn").instantiate()
	root.add_child(ui)
	Save.prefix="user://qa20_practice_"
	ui.prefs.merge({"lang":0,"speed":3,"sound":0,"music":0,"scale":1.,"look":0,"tray3d":true,"reduced":false},true)
	var active:=game(5,"boss")
	active.roll(false,[1,1,2,3,4])
	ui.launch(active)
	await key(KEY_L)
	await key(KEY_P)
	verify(ui.page=="hall","no drills in live run")
	await key(KEY_ESCAPE)
	ui.to_menu()
	var baseline:Dictionary=ui.restored.duplicate(true)
	var profile:Dictionary=ui.profile.duplicate(true)
	var saved:=FileAccess.get_sha256(Save.prefix+"run.dat")
	await shot("menu")
	await click(Vector2(1438,883))
	verify(ui.page=="drills20","menu click")
	if ui.page!="drills20":quit(1);return
	await shot("grid")
	await key(KEY_1)
	verify(ui.page=="practice20" and ui.hall.cast_key=="boss1","first")
	await hit(false)
	await key(KEY_H)
	await key(KEY_X)
	await key(KEY_V)
	await hit(true)
	await shot("king")
	await key(KEY_RIGHT)
	await click(Vector2(576,215))
	verify(ui.s.fight.pick==0,"target click")
	ui.prefs.speed=2
	await hit(true)
	await key(KEY_RIGHT)
	await key(KEY_H)
	await key(KEY_H)
	await shot("clock")
	var layout:Array=ui.toss.centers.duplicate()
	await click(ui.toss.centers[1])
	verify(ui.s.fight.trades==1,"die click")
	await key(KEY_V)
	await hit(true)
	await key(KEY_R)
	verify(layout==ui.toss.centers,"reset keeps positions")
	verify(ui.last20.is_empty() and not ui.s.fight.trades and ui.completed20.size()==3,"reset")
	await key(KEY_ESCAPE)
	ui.prefs.tray3d=false
	ui.prefs.lang=1
	ui.prefs.scale=1.15
	ui.render()
	await shot("grid_en")
	var moves:=[[KEY_E],[KEY_4,KEY_X,KEY_V],[KEY_Q],[KEY_Z],[KEY_2],[KEY_5,KEY_X,KEY_V]]
	for i in moves.size():
		await key(KEY_4+i)
		for code in moves[i]:await key(code)
		await hit(true)
		if i==5:await shot("oracle")
		await key(KEY_ESCAPE)
	verify(ui.completed20.size()==9 and ui.page=="drills20","nine solved")
	await key(KEY_ESCAPE)
	verify(ui.page=="menu" and not ui.s and not ui.r and ui.stack.is_empty(),"return")
	ui.prefs.tray3d=true
	ui.render()
	await key(KEY_L)
	await key(KEY_P)
	await key(KEY_7)
	await key(KEY_ESCAPE)
	await key(KEY_ESCAPE)
	verify(ui.page=="hall","return to tour")
	await key(KEY_ESCAPE)
	verify(ui.profile==profile and baseline==ui.restored and saved==FileAccess.get_sha256(Save.prefix+"run.dat"),"save isolation")
	ui.dispatch("continue")
	verify(ui.page=="round" and ui.s.streams==baseline.streams and ui.s.values==baseline.values,"resume")
	print("ScreensDrills20 ",checks," checks, ",bad," failures")
	ui.queue_free()
	await process_frame
	await process_frame
	quit(int(bad>0))
