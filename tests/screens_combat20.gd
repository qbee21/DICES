extends "res://tests/screens15.gd"

const Foley=preload("res://scripts/audio/foley.gd")
var capture:=false
var frames:=0
var folder:="res://.tools/clash_frames/"

func frame()->void:
	await process_frame
	if capture:
		await RenderingServer.frame_post_draw
		var err:=root.get_texture().get_image().save_png(folder+"%05d.png"%frames)
		if err!=OK:quit(1)
		frames+=1

func snap(name:String)->void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.tools/duel20_"+name+".png")

func setup(kind:String)->Run:
	var cases:={"boss1":5,"boss2":10,"boss3":15,"boss4":20,"winter17":5,"oracle17":10}
	var solo:=cases.has(kind)
	var r:=game(cases.get(kind,12),"boss" if solo else "pack")
	var s:=r.s
	if solo:
		s.route.art=kind
		s.route.hidden=kind in ["winter17","oracle17"]
		s.defer=floor(s.target*.47)
		if kind=="boss3":s.fight.block=s.target
		if kind=="boss4":s.dice[0].trait_id=24
	else:
		s.route.art="pack" if kind in ["spill","sweep"] else kind
		if kind in ["pack","medics","sappers"]:r.tactic("target",1)
		if kind=="sappers":s.fight.turn=1
		if kind=="medics":s.defer=105.
		if kind=="spill":s.defer=s.fight.hp[0]+250.
		if kind=="sweep":s.defer=2.*s.target
	verify(r.roll(false,[1,1,2,3,5]),kind+" ready")
	return r

func show(kind:String,fast:bool=false,flat:bool=false,skip:bool=false)->void:
	var r:=setup(kind)
	var s:=r.s
	ui.prefs.speed=1 if fast else 3
	ui.prefs.tray3d=not flat
	ui.launch(r)
	ui.notice.hide()
	var before:=r.forecast()
	var old_hp:Array=s.fight.hp.duplicate()
	for i in (15 if capture else 2):await frame()
	ui.last_action=-1000
	ui.dispatch("bank")
	var node=ui.layer.get_node_or_null("Clash")
	verify(node!=null and ui.busy and r.last.attack==before,kind+" uses forecast")
	if not node:return
	var saved:=s.duplicate(true)
	verify(node.full!=fast and (node.stage==null)==flat,kind+" mode")
	verify(node.actors.size()==old_hp.size(),kind+" actors")
	match kind:
		"boss3":verify(node.actors[0].blocked and before.damage==0.,"zero damage still blocks")
		"winter17","oracle17","boss1","boss2","boss4":
			verify(node.actors[0].phase and node.actors[0].action==before.effect and before.effect!="",kind+" counter")
		"medics":verify(node.actors[0].action=="heal" and node.actors[1].restore>0,"heal")
		"sappers":verify(node.actors[0].action=="fuse" and node.actors[1].action=="guard","two reactions")
		"pack":verify(node.actors[0].action=="take" and node.actors[1].action=="guard","double response")
		"spill":verify(node.actors[0].dead and node.actors[1].dealt>0. and not node.actors[1].dead,"overflow")
		"sweep":verify(node.actors[0].dead and node.actors[1].dead,"both defeated")
	var captured:=false
	var reacted:=false
	var suffix:="_flat" if flat else ""
	while ui.busy and is_instance_valid(node):
		if not reacted and node.beat>=.39:
			reacted=true
			if not flat:
				verify(ui.hall.cast[node.picked].recoil>0. and ui.hall.cast[node.picked].get_parent()==ui.stage20,"live 3D pose")
			if skip:
				await key(KEY_TAB)
				break
		if not fast and not capture and not captured and node.beat>=(.46 if kind in ["spill","sweep","boss3"] else .73):
			captured=true
			await snap(kind+suffix)
		await frame()
	while ui.busy:await frame()
	verify(s==saved and s.banks==1 and not ui.layer.has_node("Clash"),kind+" single settlement")
	verify(ui.stage20.actors.is_empty() and ui.stage20.render_target_update_mode==SubViewport.UPDATE_DISABLED,"viewport released")
	for pawn in ui.hall.cast:verify(pawn.get_parent()==ui.hall and pawn.recoil==0.,"cast restored")
	if capture:
		for i in 12:await frame()

func miss(protected:bool)->void:
	var r:=game(12,"pack")
	var s:=r.s
	s.rule=2
	s.shield=protected
	s.route.art="pack"
	for i in 4:s.dice[i].faces.fill([2,3,4,6][i])
	ui.prefs.speed=3
	ui.prefs.tray3d=true
	ui.launch(r)
	ui.last_action=-1000
	ui.dispatch("roll")
	verify(r.last.event=="bust" and s.stats.busts==1,"miss")
	var copy:=s.duplicate(true)
	if not protected:
		while ui.busy and not ui.layer.has_node("Clash"):await frame()
		var fx=ui.layer.get_node_or_null("Clash")
		verify(fx and fx.retaliate_only and not find_strike(),"miss only shows response")
		verify(fx and fx.actors[0].action=="take" and fx.actors[1].action=="guard","miss effects match commit")
		await key(KEY_TAB)
	else:
		verify(r.last.attack.is_empty(),"protected miss no response")
		var false_reply:=false
		while ui.busy:
			if ui.layer.has_node("Clash"):false_reply=true
			await frame()
		verify(not false_reply,"no false reply")
	while ui.busy:await frame()
	verify(s==copy and ui.stage20.actors.is_empty(),"miss once")

func disabled()->void:
	for mode in [0,1,2]:
		var r:=setup("medics")
		ui.prefs.reduced=mode==0
		ui.prefs.speed=2 if mode==1 else 0
		ui.prefs.particles=false
		ui.prefs.flash=false
		ui.prefs.shake=false
		ui.launch(r)
		ui.last_action=-1000
		ui.dispatch("bank")
		if mode==2:
			verify(ui.busy and not find_strike() and not ui.hall.kick,"effects disabled")
			await key(KEY_TAB)
			await process_frame
		verify(not ui.busy and r.s.banks==1 and not ui.layer.has_node("Clash"),"instant or skipped")
	ui.prefs.speed=2
	ui.dispatch("setting","speed")
	verify(ui.prefs.speed==3,"cinematic setting")
	ui.dispatch("setting","speed")
	verify(ui.prefs.speed==0,"cycle speed")

func audio_test()->void:
	var f:=Foley.new()
	var distinct:=[]
	for i in 3:
		var clip:=f.contact(i)
		var data:=clip.data
		var peak:=0
		for j in range(0,data.size(),2):peak=maxi(peak,absi(data.decode_s16(j)))
		verify(data.decode_s16(0)==0 and data.decode_s16(data.size()-2)==0,"silent endpoints")
		verify(peak>400 and peak<=11400 and clip==f.contact(i),"level, cache")
		verify(data not in distinct,"unique contact")
		distinct.append(data)

func _initialize()->void:
	await process_frame
	if "--qa" not in OS.get_cmdline_user_args():quit(1);return
	capture="--reel" in OS.get_cmdline_user_args()
	if capture:DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	ui=load("res://scenes/main.tscn").instantiate()
	root.add_child(ui)
	Save.prefix="user://qa20_motion_"
	ui.prefs.merge({"lang":0,"sound":0,"music":0,"scale":1.,"look":0,"particles":true,"flash":true,"shake":true,"reduced":false},true)
	audio_test()
	var roster:=["boss1","medics","boss3","boss2","spill","boss4","pack","sappers","winter17","oracle17","sweep"]
	for id in roster:await show(id)
	if not capture:
		await show("boss2",true,false,true)
		await show("medics",false,true)
		await show("sweep",false,true,true)
		await miss(false)
		await miss(true)
		await disabled()
	if capture:print("Reel frames ",frames)
	print("ScreensCombat20 ",checks," checks, ",bad," failures")
	ui.queue_free()
	await process_frame
	await process_frame
	quit(int(bad>0))
