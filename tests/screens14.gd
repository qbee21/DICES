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
	root.get_texture().get_image().save_png("res://.tools/fourteen_"+name+".png")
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
	Save.prefix="user://qa17_fourteen_"
	ui.prefs.lang=0
	ui.prefs.speed=0
	ui.prefs.look=0
	ui.prefs.scale=1.0
	ui.prefs.sound=0
	ui.prefs.music=0
	ui.prefs.reduced=false
	ui.prefs.particles=true
	ui.prefs.flash=true
	var r:=Run.new("ROAD")
	r.s.stage=5
	ui.launch(r)
	var before:=r.s.duplicate(true)
	await key(KEY_R)
	verify(ui.alt_stage==5 and before==r.s,"switch preview")
	await snap("rival")
	await click(Vector2(1600,650))
	verify(ui.alt_stage==-1 and before==r.s,"cancel preview")
	await key(KEY_R)
	await key(KEY_ENTER)
	verify(ui.page=="round" and r.s.route.art=="raven14","enter rival")
	r.roll(false,[5,5,5,1,3])
	ui.changed()
	await snap("raven")
	r.s.defer=r.s.target
	r.bank()
	ui.changed()
	await key(KEY_G)
	verify(ui.page=="reward" and Run.T.choices(r.s).size()==3,"trophy gate")
	await key(KEY_3)
	verify(r.s.stats.trophies==[71],"pick rival trophy")
	ui.launch(game(3,"fight"))
	ui.r.roll(false,[0,1,1,3,5])
	ui.changed()
	await snap("live")
	ui.r.bust()
	ui.changed()
	await snap("closed")
	verify(not Run.E.unlocked(ui.s),"bust closes safe")
	var elite:=Run.new("ROAD")
	elite.s.stage=4
	verify(elite.start(3),"enter tower path")
	elite.roll(false,[5,5,5,1,3])
	ui.launch(elite)
	await snap("tower")
	ui.launch(game(3,"fight"))
	ui.r.roll(false,[0,0,0,0,0])
	ui.r.bank()
	ui.changed()
	await snap("victory")
	before=ui.s.duplicate(true)
	await key(KEY_G)
	verify(ui.page=="bet14","open gamble")
	await snap("bet")
	await key(KEY_ESCAPE)
	verify(ui.page=="reward" and before==ui.s,"safe cancel")
	await key(KEY_G)
	await key(KEY_1)
	verify(ui.page=="reward" and ui.s.fight.has("gamble"),"result")
	before=ui.s.duplicate(true)
	await key(KEY_G)
	verify(ui.page=="reward" and before==ui.s,"no repeat")
	await snap("win")
	await key(KEY_ENTER)
	verify(ui.page=="room" and ui.s.free=="crypt14","extra room")
	await snap("safe")
	await key(KEY_1)
	await key(KEY_2)
	verify(ui.s.flips==2 and ui.s.event.pick==0,"single choice")
	await key(KEY_ENTER)
	verify(ui.page=="shop","normal shop retained")
	for name in Run.E.STORIES+Run.E.DEALERS+Run.E.SECRETS:
		r=game(2,"pack")
		r.s.chips=12
		r.s.bolts=1
		Run.M.give(r.s,79)
		Run.Rooms.enter(r.s,name)
		ui.launch(r)
		ui.render()
		await snap(name)
		await click(Vector2(545,862))
		verify(ui.s.event.done and ui.s.event.pick==0,"click "+name)
	ui.prefs.lang=1
	ui.prefs.scale=1.15
	ui.launch(Run.new("ROAD"))
	ui.dispatch("select_node",[3,3])
	await snap("elite")
	ui.dispatch("select_node",[4,0])
	await key(KEY_R)
	await snap("en")
	r=game(2,"pack")
	Run.Rooms.enter(r.s,"dealer14")
	ui.launch(r)
	await snap("enstore")
	ui.queue_free()
	await create_timer(.3).timeout
	print("Screens14 ",checks," checks, ",bad," failures")
	quit(int(bad>0))
