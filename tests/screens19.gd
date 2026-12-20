extends "res://tests/screens15.gd"

func snap(name:String)->void:
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.tools/v19_"+name+".png")

func check_battle()->void:
	var r:=game(20,"boss",[114,115,118,121,123])
	var s:=r.s
	s.owned=s.active.duplicate()
	for i in 5:s.dice[i].trait_id=[3,8,16,15,23][i]
	r.roll(false,[5,5,5,1,2])
	ui.launch(r)
	ui.notice.hide()
	await snap("table")
	var before:=s.duplicate(true)
	await key(KEY_K)
	verify(ui.page=="arsenal19","show build")
	await snap("build")
	ui.prefs.lang=1
	ui.prefs.scale=1.15
	ui.render()
	await snap("build_en")
	ui.prefs.lang=0
	ui.prefs.scale=1.
	await key(KEY_ESCAPE)
	await key(KEY_A)
	await key(KEY_4)
	verify(ui.page=="powers19" and ui.target19==3 and ui.focus19==2,"magnet")
	await snap("cast")
	ui.prefs.lang=1
	ui.prefs.scale=1.15
	ui.render()
	await snap("cast_en")
	ui.prefs.lang=0
	ui.prefs.scale=1.
	await key(KEY_RIGHT)
	verify(ui.focus19==3 and s==before,"switch, preview")
	await key(KEY_ESCAPE)
	verify(ui.page=="round" and s==before,"cancel")
	await key(KEY_A)
	await key(KEY_4)
	await key(KEY_ENTER)
	verify(r.preview.id==7 and s.values[3]==6 and not s.charge19,"quad")
	ui.dispatch("cast19")
	verify(s.stats.skills19[2]==1,"repeat")
	var loaded:=Run.new("",0,Save.read("run.dat"))
	verify(loaded.preview==r.preview and not loaded.s.charge19,"saved")
	s.tries=5
	r.tactic("pin",1)
	r.tactic("pin",2)
	verify(r.bank(),"first strike")
	for faces in [[0,0,2,2,2],[4,4,0,1,3],[0,1,2,3,4],[1,1,1,3,4]]:
		if s.fight.turn%2==0:
			r.tactic("pin",1)
			r.tactic("pin",2)
		elif s.flips:r.tactic("flip",0)
		verify(r.roll(false,faces) and r.bank(),"record strike")
	verify(s.phase=="lost" and s.stats.top19.size()==5 and s.stats.top19[0].damage==s.stats.best,"top five")
	ui.changed()
	await snap("lost")
	ui.dispatch("report19")
	verify(ui.page=="report19","stats")
	await snap("report")
	await key(KEY_ESCAPE)
	ui.dispatch("retry19",false)
	verify(ui.page=="map" and ui.s.key==s.key and ui.s.stage==1 and ui.s.stats.top19.is_empty(),"fresh replay")
	ui.to_menu()
	ui.dispatch("stats")
	ui.dispatch("record",0)
	ui.dispatch("report19")
	await snap("history")
	ui.back()
	ui.dispatch("retry19",false)
	verify(ui.page=="replace19","protect active")
	ui.back()
	verify(ui.page=="record" and ui.restored.key==s.key,"cancel replace")
	ui.profile.history[0].mode=1
	ui.profile.days=["TEST"]
	ui.dispatch("retry19",false)
	ui.dispatch("retry19",true)
	verify(ui.page=="map" and ui.s.mode==0 and ui.profile.days==["TEST"],"daily practice is unranked classic")

func check_forge()->void:
	var r:=Run.new("TEMPER")
	var s:=r.s
	Run.Rooms.enter(s,"grandforge")
	ui.launch(r)
	verify(ui.op19==1,"usable on plain")
	await snap("forge")
	await key(KEY_DOWN)
	ui.dispatch("fi",4)
	ui.dispatch("option19",2)
	var copy:Dictionary=s.duplicate(true)
	var mark:int=Run.Forge19.options(s,2)[2]
	await key(KEY_SPACE)
	verify(ui.page=="dice" and ui.lens_copy.dice[0].etch[4]==mark and s==copy,"engrave preview")
	await key(KEY_ESCAPE)
	verify(ui.page=="room" and ui.fi==4 and ui.op19==2 and ui.offer19==2,"return")
	await snap("etch")
	await key(KEY_ENTER)
	verify(s.event.done and s.dice[0].etch[4]==mark,"confirm")
	ui.dispatch("action",0)
	verify(s.stats.forged19==1,"no second purchase")
	r=Run.new("SAMPLE")
	s=r.s
	r.start(0)
	Run.Rooms.detour19(s)
	r.roll(false,[0,0,0,0,0])
	r.bank()
	while s.phase!="room" and s.stage==1:
		if not r.advance():break
	ui.launch(r)
	ui.dispatch("action",0)
	var cash:int=s.chips
	await snap("detour")
	await key(KEY_J)
	verify(ui.page=="shop" and s.chips==cash-3,"second stop")
	s.active=[114,117]
	s.owned=s.active.duplicate()
	s.counterfeit=true
	s.shop_start=s.stats.buys
	s.goods=[]
	for slot in [115,116,118,119,120]:s.goods.append({"kind":"r","id":slot,"price":6,"sold":false})
	Run.M.price_shelf(s)
	ui.render()
	verify(ui.partner19(115)==21 and ui.partner19(116)==22,"partners")
	await snap("shop")
	await key(KEY_1)
	verify(115 in s.active and s.goods[1].price==9 and s.chips==cash-3,"free and surcharge")

func _initialize()->void:
	await process_frame
	if "--qa" not in OS.get_cmdline_user_args():quit(1);return
	ui=load("res://scenes/main.tscn").instantiate()
	root.add_child(ui)
	Save.prefix="user://qa19_launch_"
	ui.prefs.merge({"lang":0,"speed":0,"sound":0,"music":0,"tray3d":true,"reduced":false,"scale":1.,"look":0,"particles":true,"materials":2,"reflections":true},true)
	await check_battle()
	await check_forge()
	print("Screens19 ",checks," checks, ",bad," failures")
	await create_timer(.5).timeout
	ui.queue_free()
	await process_frame
	await process_frame
	quit(int(bad>0))
