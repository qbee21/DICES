extends "res://tests/screens15.gd"

const TEST:=Run.D.TEST_DIFFICULTY
const FIRST:=Run.D.FIRST_ASCENT
const SECOND:=FIRST+1
const LAST:=FIRST+Run.D.ASCENT_LEVELS-1

func compare_rules()->void:
	for mode in [0,2,3]:
		var level:=Run.new("LEVEL",FIRST,{},7,mode)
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

func migrate_profiles()->void:
	ui.profile.erase("ascent_unlocked")
	ui.merge_profile({"unlocked":3,"runs":11})
	verify(ui.profile.ascent_unlocked==1 and ui.profile.runs==11,"legacy profile below IV victory starts at one")
	ui.profile.erase("ascent_unlocked")
	ui.merge_profile({"unlocked":4,"runs":21})
	verify(ui.profile.ascent_unlocked==2 and ui.profile.runs==21,"past IV victory starts with level two available")
	ui.merge_profile({"unlocked":4,"ascent_unlocked":4})
	verify(ui.profile.ascent_unlocked==4,"existing ascent unlocks survive migration")

func _initialize()->void:
	if "--qa" not in OS.get_cmdline_user_args():quit(1);return
	compare_rules()
	await process_frame
	ui=load("res://scenes/main.tscn").instantiate()
	root.add_child(ui)
	Save.prefix="user://qa21_difficulty_"
	ui.prefs.merge({"lang":0,"sound":0,"music":0,"reduced":true,"scale":1.0},true)
	migrate_profiles()
	ui.profile.merge({"unlocked":0,"ascent_unlocked":1,"days":[],"ach":[],"history":[]},true)
	ui.restored={}
	ui.dispatch("new")
	verify(ui.diff==FIRST and ui.difficulty_available(FIRST),"fresh profile begins on former IV")
	ui.dispatch("diff",3)
	verify(ui.diff==FIRST,"old progression is absent from difficulty selection")
	ui.dispatch("diff",SECOND)
	verify(ui.diff==FIRST and not ui.difficulty_available(SECOND),"next level requires a win")
	await snap("ascent_first")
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
	verify(ui.profile.unlocked==0 and ui.profile.ascent_unlocked==1 and ui.profile.history[0].diff==TEST,"no unlock from test")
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
	verify(ui.page=="replace_start","practice protects active run")
	ui.dispatch("confirm_start",ui.today())
	verify(ui.s.mode==0 and ui.s.key==ui.today() and ui.profile.days.is_empty(),"practice spares daily")
	ui.to_menu()
	ui.dispatch("new")
	ui.dispatch("mode",1)
	var previous:=Save.read("run.dat")
	ui.dispatch("start")
	verify(ui.page=="replace_start" and ui.profile.days.is_empty(),"daily waits for consent")
	ui.back()
	ui.dispatch("confirm_start",ui.today())
	verify(ui.page=="new" and ui.profile.days.is_empty() and Save.read("run.dat")==previous,"cancel protects daily and save")
	ui.dispatch("start")
	ui.dispatch("confirm_start","yesterday")
	verify(ui.page=="new" and ui.profile.days.is_empty(),"midnight requires fresh consent")
	ui.dispatch("start")
	ui.dispatch("confirm_start",ui.today())
	verify(ui.s.mode==1 and ui.s.diff==0 and ui.profile.days==[ui.today()],"official daily")
	ui.to_menu()
	ui.dispatch("new")
	ui.dispatch("mode",1)
	ui.dispatch("start")
	verify(ui.page=="new","no second official daily")
	select_test()
	ui.dispatch("start")
	ui.dispatch("confirm_start",ui.today())
	verify(ui.s.diff==TEST and ui.s.mode==0,"practice after daily")
	ui.profile.unlocked=3
	ui.launch(Run.new("LEGACY_IV",3))
	ui.s.phase="victory"
	ui.persist()
	verify(ui.profile.unlocked==4 and ui.profile.ascent_unlocked==2,"finishing former IV also opens the new second level")
	ui.profile.ascent_unlocked=1
	ui.to_menu()
	ui.dispatch("new")
	ui.seed_text="ASCENT_UI"
	ui.dispatch("start")
	verify(ui.page=="replace_start","classic protects active run")
	var confirm:Array=ui.buttons.filter(func(b):return b.text==ui.t("start"))
	verify(confirm.size()==1,"explicit confirmation button")
	if confirm:confirm[0].pressed.emit()
	verify(ui.s.diff==FIRST and ui.s.mode==0,"default entry starts at first level")
	ui.dispatch("saves")
	ui.dispatch("continue")
	verify(ui.s.diff==FIRST and Save.read("run.dat").diff==FIRST,"ascent survives save and continue")
	ui.s.phase="victory"
	ui.persist()
	verify(ui.profile.ascent_unlocked==2 and ui.profile.history[0].diff==FIRST,"first win unlocks level two and saves record")
	verify(Save.read("profile.dat").ascent_unlocked==2,"unlocked ascent persists")
	ui.to_menu()
	ui.dispatch("new")
	ui.dispatch("diff",SECOND)
	verify(ui.diff==SECOND and ui.difficulty_available(SECOND),"newly unlocked level can be selected")
	ui.dispatch("mode",1)
	verify(ui.diff==0 and not ui.difficulty_available(SECOND),"daily selects the legacy daily rules")
	ui.dispatch("mode",0)
	verify(ui.diff==FIRST,"returning to classic selects first level")
	ui.profile.ascent_unlocked=5
	ui.dispatch("diff",LAST)
	await snap("ascent_last")
	ui.profile.ascent_unlocked=2
	ui.launch(Run.new("ASCENT_SPRINT",LAST,{},0,2))
	ui.s.phase="victory"
	ui.persist()
	verify(ui.profile.ascent_unlocked==2,"winning a sprint does not unlock classic levels")
	ui.launch(Run.new("ASCENT_MAX",LAST))
	ui.s.phase="victory"
	ui.persist()
	verify(ui.profile.ascent_unlocked==5,"final level never unlocks a nonexistent sixth level")
	ui.queue_free()
	await process_frame
	await process_frame
	print("Difficulty ",checks," checks, ",bad," failures")
	quit(int(bad>0))
