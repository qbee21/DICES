extends SceneTree
var ui
var fails:=0
var visual:=false

func _initialize() -> void:
	await process_frame
	if not "--qa" in OS.get_cmdline_user_args():
		quit(1)
		return
	visual=DisplayServer.get_name()!="headless"
	ui=load("res://scenes/main.tscn").instantiate()
	root.add_child(ui)
	ui.restored={}
	ui.prefs.speed=2
	ui.prefs.music=0
	ui.prefs.sound=0
	await snap("menu")
	ui.dispatch("new")
	ui.seed_text="SAMPLE"
	ui.dispatch("start")
	await snap("map")
	ui.dispatch("node",0)
	await snap("initial")
	ui.dispatch("roll")
	await snap("round")
	ui.dispatch("toggle",0)
	await snap("hold")
	ui.dispatch("combos")
	await snap("combos")
	ui.back()
	ui.dispatch("dice")
	await snap("dice")
	ui.back()
	ui.s.chips=99
	ui.s.bank=ui.s.target
	ui.r.finish_attempt()
	ui.changed()
	await snap("reward")
	ui.dispatch("advance")
	await snap("shop")
	for i in 5:
		ui.dispatch("offer",i)
		await snap("offer"+str(i))
		ui.back()
	ui.dispatch("offer",0)
	ui.dispatch("confirm")
	verify(ui.s.active.size()==1)
	ui.dispatch("relic",ui.s.active[0])
	await snap("relic")
	ui.dispatch("move",false)
	verify(ui.s.reserve.size()==1)
	ui.dispatch("advance")
	verify(ui.s.phase=="map")
	ui.dispatch("pause")
	ui.dispatch("saves")
	ui.dispatch("continue")
	verify(ui.s.stage==2)
	ui.to_menu()
	ui.dispatch("options")
	await snap("options")
	ui.dispatch("setting","lang")
	ui.dispatch("setting","keys")
	await snap("keys")
	ui.back()
	ui.back()
	ui.dispatch("journal")
	for i in [0,1,2,3,4,5,6]:
		ui.dispatch("tab",i)
		await snap("journal"+str(i))
	ui.back()
	ui.prefs.lang=0
	ui.dispatch("learn")
	for action in ["roll","toggle","toggle","roll","hot","bank","tut","tut","tut"]:
		ui.last_action=-1000
		ui.dispatch(action,1 if ui.s and ui.s.held else 0)
		await process_frame
	verify(ui.page=="menu")
	ui.dispatch("continue")
	ui.dispatch("node",0)
	ui.s.tries=1
	ui.r.bust()
	ui.changed()
	await snap("lost")
	ui.dispatch("finish")
	ui.dispatch("stats")
	ui.dispatch("tab",5)
	ui.dispatch("record",0)
	await snap("history")
	ui.back()
	ui.back()
	if visual and "--sizes" in OS.get_cmdline_user_args():
		for size in [Vector2i(1280,720),Vector2i(1920,1080),Vector2i(2560,1440),Vector2i(1440,900)]:
			root.size=size
			await create_timer(0.25).timeout
			await snap("size"+str(size.x))
	ui.queue_free()
	await create_timer(0.45).timeout
	print("UI completed; failures: ",fails)
	quit(int(fails>0))

func verify(cond:bool) -> void:
	if not cond:
		fails+=1
		print("FAIL on ",ui.page)
func snap(id:String) -> void:
	await process_frame
	if not visual:return
	await RenderingServer.frame_post_draw
	var img:=root.get_texture().get_image()
	print(id," ",img.get_size())
	img.save_png("res://.tools/"+id+".png")
