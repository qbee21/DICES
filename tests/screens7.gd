extends SceneTree
const Run=preload("res://scripts/core/run.gd")
const Save=preload("res://scripts/core/storage.gd")
const M=preload("res://scripts/core/market.gd")
var ui
var bad:=0
var checks:=0
func verify(ok:bool,what:String)->void:
	checks+=1
	if not ok:
		bad+=1
		print("FAIL ",what)
func snap(id:String)->void:
	await process_frame
	if DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	var img:=root.get_texture().get_image()
	img.save_png("res://.tools/seven_"+id+".png")
func _initialize()->void:
	await process_frame
	if not "--qa" in OS.get_cmdline_user_args():quit(1);return
	ui=load("res://scenes/main.tscn").instantiate()
	root.add_child(ui)
	Save.prefix="user://qa17_visual_"
	ui.prefs.lang=0
	ui.prefs.sound=0
	ui.prefs.music=0
	ui.prefs.reduced=false
	ui.prefs.speed=0
	ui.prefs.scale=1.0
	ui.prefs.look=0
	ui.profile.days=[]
	ui.profile.ach=[]
	ui.restored={}
	ui.render()
	await snap("menu")
	ui.dispatch("new")
	await snap("locked")
	ui.profile.ach=range(16)
	ui.dispatch("starter",6)
	await snap("new")
	ui.dispatch("mode",1)
	await snap("daily")
	ui.dispatch("start")
	verify(ui.s.mode==1 and ui.s.key==ui.today(),"daily")
	ui.to_menu()
	ui.dispatch("new")
	ui.dispatch("mode",1)
	ui.dispatch("start")
	verify(ui.page=="new","no daily retries")
	ui.dispatch("mode",0)
	ui.dispatch("starter",6)
	ui.seed_text="SAMPLE"
	ui.dispatch("start")
	ui.dispatch("confirm_start","SAMPLE")
	ui.dispatch("mission")
	await snap("map")
	ui.dispatch("select_node",[4,0])
	await snap("chart")
	ui.dispatch("select_node",[0,0])
	verify(ui.page=="map" and ui.offset==0,"chart")
	ui.dispatch("select_node",[0,1])
	await snap("elite")
	ui.dispatch("offset",0)
	ui.dispatch("node",0)
	ui.s.active+=[35,36,37]
	ui.s.dice[0].etch.fill(6)
	ui.s.dice[1].trait_id=23
	ui.s.dice[2].trait_id=24
	ui.s.dice[3].trait_id=16
	ui.s.dice[4].trait_id=15
	ui.s.target=47000.0
	Run.Combat.enter(ui.s)
	ui.r.roll(false,[1,1,1,2,2])
	ui.r.toggle(0)
	ui.r.toggle(1)
	ui.r.roll(false,[0,0,1,2,2])
	ui.changed()
	await create_timer(2.4).timeout
	await snap("hot")
	ui.s.target=1e15
	Run.Combat.enter(ui.s)
	ui.dispatch("tricks")
	await snap("tricks")
	ui.dispatch("trick",[1,2])
	verify(ui.s.cheated and ui.page=="round","trick")
	ui.s.levels[2]=5
	ui.dispatch("combos")
	ui.dispatch("evolve",2)
	await snap("evo")
	ui.dispatch("branch",1)
	verify(ui.s.path[2]==1,"specialize")
	ui.back()
	ui.dispatch("dice")
	await snap("faces")
	ui.back()
	ui.dispatch("links")
	await snap("links")
	ui.dispatch("tab",0)
	await snap("ach")
	ui.back()
	ui.dispatch("bank")
	while ui.busy:await process_frame
	ui.r.roll(false,[5,5,0,1,3])
	ui.r.toggle(0)
	ui.r.toggle(1)
	ui.r.roll(false,[5,5,1,2,3])
	verify(ui.s.stats.busts==1,"bust")
	ui.s.contract=5
	ui.s.bank=ui.s.target
	ui.r.finish_attempt()
	ui.changed()
	await snap("push")
	ui.dispatch("push",false)
	ui.dispatch("advance")
	ui.s.chips=99
	for name in Run.Rooms.NAMES:
		Run.Rooms.enter(ui.s,name)
		ui.changed()
		await snap(name)
		if ui.page=="shop":
			ui.dispatch("offer",0)
			await snap(name+"_offer")
			ui.back()
		else:
			if name in ["pawn","altar","scrap"]:
				ui.dispatch("sac",ui.s.active[0])
				if name!="pawn":ui.dispatch("sac",ui.s.active[1])
			if name=="forge":ui.di=1
			ui.dispatch("action",1)
			verify(ui.s.event.done,name)
	ui.s.free=""
	ui.s.stage=8
	ui.s.mode=2
	ui.s.goal=8
	ui.s.phase="map"
	ui.s.active=[1,2,3,4,5]
	ui.r.start(0)
	ui.s.target=2
	ui.r.roll(false,[0,0,0,0,0])
	ui.changed()
	ui.last_action=0
	ui.dispatch("bank")
	# The number of triggered relics now determines the lead-in to the strike.
	verify(ui.busy and ui.layer.has_node("Tally"),"sprint final strike")
	while ui.busy:await process_frame
	verify(ui.page=="victory","win sprint")
	await snap("win")
	ui.dispatch("advance")
	verify(ui.s.endless,"endless")
	ui.dispatch("advance")
	ui.s.rooms=[]
	ui.dispatch("advance")
	verify(ui.s.stage==9,"stage after sprint")
	ui.profile.unlocked=4
	ui.prefs.lang=1
	ui.dispatch("options")
	ui.dispatch("setting","look")
	verify(ui.prefs.look==1,"palette")
	ui.back()
	ui.prefs.scale=1.15
	ui.render()
	await snap("english")
	ui.queue_free()
	await create_timer(0.2).timeout
	print("Screens7 ",checks," checks, ",bad," failures")
	quit(int(bad>0))
