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
	root.get_texture().get_image().save_png("res://.tools/eight_"+name+".png")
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

func _initialize()->void:
	await process_frame
	if "--qa" not in OS.get_cmdline_user_args():quit(1);return
	ui=load("res://scenes/main.tscn").instantiate()
	root.add_child(ui)
	Save.prefix="user://qa17_demo_"
	ui.prefs.lang=0
	ui.prefs.speed=0
	ui.prefs.look=0
	ui.prefs.scale=1.0
	ui.prefs.sound=0
	ui.prefs.music=0
	ui.prefs.reduced=false
	ui.prefs.particles=true
	ui.prefs.flash=true
	ui.launch(Run.new("SAMPLE"))
	var state:Dictionary=ui.s.duplicate(true)
	await snap("map")
	await click(ui.point8(1,1))
	verify(ui.view_lane==1 and ui.page=="map","inspect")
	await snap("elite")
	await key(KEY_3)
	await snap("chest")
	verify(ui.view_lane==2 and ui.s==state,"chest forecast")
	await click(ui.point8(5,0))
	verify(ui.view_stage==5 and ui.s==state,"boss preview")
	await snap("overview")
	await key(KEY_ENTER)
	verify(ui.page=="map" and ui.view_stage==1,"back to now")
	await key(KEY_3)
	await key(KEY_ENTER)
	verify(ui.s.free=="treasury" and ui.page=="shop","chest")
	await snap("treasure")
	await key(KEY_2)
	verify(ui.page=="shop" and 64 in ui.s.active,"shop shortcut")
	await key(KEY_ENTER)
	verify(ui.page=="shop" and ui.s.goods[1].sold,"confirm offer")
	ui.dispatch("advance")
	verify(ui.s.stage==2 and ui.s.levels[4]==2 and ui.view_lane==2,"route change")
	await snap("step")
	await key(KEY_1)
	verify(ui.view_lane==2,"can't jump")
	await key(KEY_ENTER)
	verify(ui.s.route.type=="pack","squad")
	ui.r.roll(false,[1,1,1,3,5])
	ui.changed()
	await key(KEY_E)
	verify(ui.s.fight.pick==1,"target with E")
	await key(KEY_Q)
	verify(ui.s.fight.pick==0,"target with Q")
	ui.r.reset()
	ui.s.state=Run.State.AwaitingRoll
	ui.r.roll(false,[1,1,3,3,5])
	ui.changed()
	await snap("squad")
	await click(Vector2(1020,204))
	verify(ui.s.fight.pick==1,"click guard")
	ui.dispatch("map")
	verify(ui.page=="map","during battle")
	await snap("battlemap")
	ui.back()
	for stage in [5,10,15,20]:
		var game:=Run.new("KING")
		game.s.stage=stage
		game.s.active=[64,65]
		game.s.owned=game.s.active.duplicate()
		game.s.dice[0].trait_id=23
		game.s.dice[3].trait_id=8
		game.start(0)
		game.roll(false,[3,3,3,1,5])
		ui.launch(game)
		await snap("boss"+str(stage))
		await key(KEY_X)
		await key(KEY_V)
		verify(ui.s.fight.mask==6,"pin")
		await snap("pin")
		ui.dispatch("saves")
		ui.dispatch("continue")
		verify(ui.s.fight.mask==6 and ui.r.forecast().block==0,"restore")
		ui.last_action=-1000
		ui.dispatch("bank")
		await create_timer(.175).timeout
		await snap("impact")
		await create_timer(.4).timeout
		verify(ui.s.fight.turn==1 and not ui.busy,"impact")
		await key(KEY_Z)
		verify(ui.s.fight.flip==0 and ui.r.forecast().block==0,"flip")
		await snap("flip")
	ui.prefs.lang=1
	ui.prefs.scale=1.15
	ui.render()
	await snap("english")
	ui.launch(Run.new("SAMPLE"))
	await snap("englishmap")
	ui.dispatch("select_node",[14,0])
	await snap("chapter")
	verify(ui.view_stage==15,"future stage")
	ui.queue_free()
	await create_timer(.6).timeout
	print("Screens8 ",checks," checks, ",bad," failures")
	quit(int(bad>0))
