extends SceneTree
const Run=preload("res://scripts/core/run.gd")
const Save=preload("res://scripts/core/storage.gd")
var ui
var bad:=0
var checks:=0
func verify(ok:bool,msg:String)->void:
	checks+=1
	if not ok:
		print("FAIL ",msg)
		bad+=1
func snap(name:String)->void:
	await process_frame
	if DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.tools/twelve_"+name+".png")
func key(code:int)->void:
	for down in [true,false]:
		var event:=InputEventKey.new()
		event.keycode=code
		event.pressed=down
		Input.parse_input_event(event)
		await process_frame
func click(pos:Vector2)->void:
	var mv:=InputEventMouseMotion.new()
	mv.position=root.get_final_transform()*pos
	Input.parse_input_event(mv)
	await process_frame
	for down in [true,false]:
		var event:=InputEventMouseButton.new()
		event.button_index=MOUSE_BUTTON_LEFT
		event.pressed=down
		event.position=mv.position
		Input.parse_input_event(event)
		await process_frame
		await process_frame

func game(depth:int,kind:String,items:Array=[])->Run:
	var r:=Run.new("TACTICS")
	var s:=r.s
	s.stage=depth
	s.active=items
	for i in s.map[depth-1].size():
		if s.map[depth-1][i].type==kind:
			verify(r.start(i),"enter "+kind)
			break
	return r

func _initialize()->void:
	await process_frame
	if "--qa" not in OS.get_cmdline_user_args():quit(1);return
	ui=load("res://scenes/main.tscn").instantiate()
	root.add_child(ui)
	Save.prefix="user://qa17_trophy_"
	ui.prefs.lang=0
	ui.prefs.speed=0
	ui.prefs.look=0
	ui.prefs.scale=1.0
	ui.prefs.sound=0
	ui.prefs.music=0
	ui.prefs.reduced=false
	ui.prefs.particles=true
	ui.prefs.flash=true
	ui.launch(killed(5))
	ui.render()
	await snap("pick")
	await key(KEY_ENTER)
	verify(ui.page=="reward" and not ui.s.stats.trophies,"no implicit pick")
	await click(Vector2(623,383))
	verify(ui.tooltip.visible and not ui.s.stats.trophies,"info does not take")
	await snap("tip")
	await key(KEY_1)
	verify(ui.s.stats.trophies==[69] and ui.page=="reward","instant keyboard pick")
	await snap("taken")
	await key(KEY_T)
	verify(ui.page=="trophies" and ui.trophy_stage==0,"trophy collection")
	await snap("cabinet")
	await key(KEY_LEFT)
	verify(ui.trophy_stage==2,"previous wraps")
	await key(KEY_2)
	verify(ui.trophy_stage==1 and ui.s.stats.trophies==[69],"inspect future")
	await key(KEY_ESCAPE)
	verify(ui.page=="reward","return")
	ui.launch(killed(10))
	await snap("second")
	await click(Vector2(1520,865))
	verify(ui.s.stats.trophies==[74],"button pick")
	ui.launch(killed(15))
	await click(Vector2(875,685))
	verify(ui.s.stats.trophies==[76],"card pick")
	for depth in [10,15,20]:
		var r:=game(depth,"boss")
		r.s.stats.trophies=[71,72,77] if depth==20 else ([71,72] if depth==15 else [71])
		r.roll(false,[5,5,5,1,3])
		ui.launch(r)
		await snap({10:"clock",15:"buyer",20:"mirror"}[depth])
		verify(ui.item_nodes.has("r71"),"active trophy on table")
		var before:=r.s.duplicate(true)
		await key(KEY_T)
		verify(ui.page=="trophies","open during fight")
		await key(KEY_T)
		verify(ui.page=="round" and before==r.s,"return to preview")
		if depth==20:
			await key(KEY_F)
			await snap("trade")
			await key(KEY_4)
			verify(r.s.fight.trades==1 and r.can_exchange(),"trade still available")
			await key(KEY_F)
			await key(KEY_5)
			verify(r.s.fight.trades==2 and not r.can_exchange(),"second exchange")
	ui.prefs.lang=1
	ui.prefs.scale=1.15
	ui.launch(killed(15))
	await snap("en")
	await key(KEY_3)
	verify(ui.s.stats.trophies==[77],"third keyboard pick")
	ui.launch(Run.new("TEST"))
	await snap("map")
	await click(Vector2(1200,69))
	verify(ui.page=="trophies","map shortcut")
	await key(KEY_ESCAPE)
	ui.launch(game(3,"cache"))
	await snap("shop")
	await key(KEY_T)
	verify(ui.page=="trophies","open from shop")
	await key(KEY_ESCAPE)
	verify(ui.page=="shop","back to shop")
	var final:=game(20,"boss")
	final.s.stats.trophies=[71,72,77]
	final.s.stats.trophy_hits={71:16,72:1}
	ui.launch(final)
	ui.r.roll(false,[5,5,5,1,3])
	ui.s.defer=ui.s.target
	ui.r.bank()
	ui.changed()
	await snap("finish")
	await key(KEY_T)
	verify(ui.page=="trophies","inspect after victory")
	await key(KEY_ESCAPE)
	verify(ui.page=="victory","return after victory")
	ui.to_menu()
	ui.dispatch("stats")
	ui.dispatch("record",0)
	await snap("record")
	await key(KEY_T)
	verify(ui.page=="trophies" and ui.s.is_empty() and ui.trophy_stage==2,"history from menu")
	await key(KEY_1)
	verify(ui.profile.history[0].stats.trophy_hits[71]==17,"historical counts")
	await snap("history")
	await key(KEY_ESCAPE)
	verify(ui.page=="record","return to record")
	ui.profile.history[0].stats.erase("trophies")
	ui.render()
	await key(KEY_T)
	verify(ui.page=="record","legacy history")
	ui.queue_free()
	await create_timer(.3).timeout
	print("Screens12 ",checks," checks, ",bad," failures")
	quit(int(bad>0))

func killed(depth:int)->Run:
	var r:=game(depth,"boss")
	r.roll(false,[5,5,5,1,3])
	r.s.defer=r.s.target
	verify(r.bank() and r.s.phase=="reward","boss defeated")
	return r
