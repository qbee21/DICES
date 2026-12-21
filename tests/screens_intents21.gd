extends "res://tests/screens15.gd"

func shot(id:String)->void:
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.tools/threat_"+id+".png")

func trial(kind:String,interrupted:bool=false)->void:
	var r:=game(9,"pack" if kind=="necro21" else "fight")
	var s:=r.s
	s.route.art=kind
	s.adaptation={"factor":1.12,"stage":9}
	if kind=="necro21":
		s.defer=s.target*.42
		r.tactic("target",1)
	ui.launch(r)
	var plan:Dictionary=r.forecast()
	verify(plan.get("intent21","")!="",kind+" prior intent")
	var faces:=[4,4,0,2,3] if interrupted else [1,1,2,3,5]
	verify(r.roll(false,faces),"roll")
	ui.render()
	var hit:=r.forecast()
	var tags:Array=ui.layer.get_children().filter(func(n):return n.has_meta("intent21"))
	verify(tags.size()==s.fight.hp.size() and tags[0].get_meta("stopped21")==interrupted,kind+" badge")
	await shot(kind+("_stop" if interrupted else ""))
	ui.last_action=-1000
	ui.dispatch("bank")
	var fx=ui.layer.get_node_or_null("Clash")
	verify(fx!=null and r.last.attack==hit,kind+" settlement")
	if not fx:return
	var copy:Dictionary=s.duplicate(true)
	var action:String={"mage21":"freeze21","chemist21":"poison21","brute21":"rage21","necro21":"revive21"}[kind]
	verify(fx.actors[0].action==("interrupt21" if interrupted else action),kind+" animation")
	while ui.busy and is_instance_valid(fx) and fx.beat<.69:await process_frame
	await shot(kind+"_fx"+("_stop" if interrupted else ""))
	await key(KEY_TAB)
	while ui.busy:await process_frame
	verify(s==copy and not ui.layer.has_node("Clash") and ui.stage20.actors.is_empty(),"skip preserves commit")
	if hit.effect:
		r.roll(false,[1,1,1,1,1])
		ui.render()
		var marks:Array=ui.layer.get_children().filter(func(b):return b.has_meta("effect17"))
		verify(marks.size()==(2 if kind=="mage21" else 1),"all marks")
		await shot(kind+"_marks")

func _initialize()->void:
	if "--qa" not in OS.get_cmdline_user_args():quit(1);return
	await process_frame
	ui=load("res://scenes/main.tscn").instantiate()
	root.add_child(ui)
	Save.prefix="user://qa21_badges_"
	ui.prefs.merge({"lang":0,"speed":3,"music":0,"sound":0,"look":0,"tray3d":true,"reduced":false,"scale":1.},true)
	var map:=Run.new("PATCH21")
	map.s.stage=7
	map.s.adaptation={"stage":7,"factor":1.12}
	ui.launch(map)
	var copy:=map.s.duplicate(true)
	ui.dispatch("select_node",[6,0])
	verify(map.s==copy and ui.buttons.any(func(b):return b.has_meta("affix21")),"elite on map")
	await shot("map")
	for kind in ["mage21","necro21","chemist21","brute21"]:await trial(kind)
	ui.prefs.tray3d=false
	ui.prefs.lang=1
	ui.prefs.scale=1.15
	await trial("mage21",true)
	print("ScreensIntents21 ",checks," checks, ",bad," failures")
	ui.queue_free()
	await process_frame
	await process_frame
	quit(int(bad>0))
