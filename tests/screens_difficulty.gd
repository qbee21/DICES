extends "res://tests/screens15.gd"

const TEST:=Run.D.TEST_DIFFICULTY

func compare_rules()->void:
	for mode in [0,2,3]:
		var level:=Run.new("LEVEL",3,{},7,mode)
		var trial:=Run.new("LEVEL",TEST,{},7,mode)
		verify(level.s.map==trial.s.map,"same routes")
		for stage in range(1,level.s.goal+1):
			for node in level.s.map[stage-1]:
				verify(Run.R.target(level.s,node,stage)==Run.R.target(trial.s,node,stage),"same target")
		for kind in Run.D.balance.upgrades:
			verify(Run.M.shop_price(level.s,kind)==Run.M.shop_price(trial.s,kind),"same price")
		for run in [level,trial]:
			run.start(2)
			Run.M.buy(run.s,1)
			run.advance()
			run.start(2)
		verify(level.s.target==trial.s.target and level.s.adaptation==trial.s.adaptation,"same adaptation")

func select_test()->void:
	var items:Array=ui.buttons.filter(func(b):return b.text==ui.t("testDifficulty"))
	verify(items.size()==1 and not items[0].disabled,"test option enabled")
	if items:items[0].pressed.emit()
	verify(ui.diff==TEST,"selected")

func _initialize()->void:
	if "--qa" not in OS.get_cmdline_user_args():quit(1);return
	compare_rules()
	await process_frame
	ui=load("res://scenes/main.tscn").instantiate()
	root.add_child(ui)
	Save.prefix="user://qa21_difficulty_"
	ui.prefs.merge({"lang":0,"sound":0,"music":0,"reduced":true,"scale":1.0},true)
	ui.profile.merge({"unlocked":0,"days":[],"ach":[],"history":[]},true)
	ui.restored={}
	ui.dispatch("new")
	ui.dispatch("diff",3)
	verify(ui.diff==0,"normal IV still locked")
	select_test()
	await snap("test_difficulty")
	ui.seed_text="LEVEL"
	ui.dispatch("start")
	verify(ui.s.diff==TEST and ui.s.mode==0,"test run")
	ui.dispatch("saves")
	ui.dispatch("continue")
	verify(ui.s.diff==TEST and Save.read("run.dat").diff==TEST,"save and continue")
	ui.s.phase="victory"
	ui.persist()
	verify(ui.profile.unlocked==0 and ui.profile.history[0].diff==TEST,"no unlock from test")
	ui.to_menu()
	ui.dispatch("journal")
	ui.dispatch("tab",4)
	await snap("test_levels")
	ui.dispatch("record",0)
	ui.dispatch("retry19")
	ui.dispatch("retry19",true)
	verify(ui.page=="map" and ui.s.diff==TEST and ui.s.key=="LEVEL","retry keeps test")
	ui.to_menu()
	ui.prefs.lang=1
	ui.prefs.scale=1.15
	ui.dispatch("new")
	ui.dispatch("mode",1)
	select_test()
	await snap("test_daily")
	ui.dispatch("start")
	verify(ui.s.mode==0 and ui.s.key==ui.today() and ui.profile.days.is_empty(),"practice spares daily")
	ui.to_menu()
	ui.dispatch("new")
	ui.dispatch("mode",1)
	ui.dispatch("start")
	verify(ui.s.mode==1 and ui.s.diff==0 and ui.profile.days==[ui.today()],"official daily")
	ui.to_menu()
	ui.dispatch("new")
	ui.dispatch("mode",1)
	ui.dispatch("start")
	verify(ui.page=="new","no second official daily")
	select_test()
	ui.dispatch("start")
	verify(ui.s.diff==TEST and ui.s.mode==0,"practice after daily")
	ui.profile.unlocked=3
	ui.launch(Run.new("LEVEL",3))
	ui.s.phase="victory"
	ui.persist()
	verify(ui.profile.unlocked==4,"regular IV still unlocks V")
	ui.queue_free()
	await process_frame
	await process_frame
	print("Difficulty ",checks," checks, ",bad," failures")
	quit(int(bad>0))
