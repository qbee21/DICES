extends SceneTree
const Strike=preload("res://scripts/ui/strike.gd")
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
	root.get_texture().get_image().save_png("res://.tools/fifteen_"+name+".png")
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

func find_strike():
	for node in ui.layer.get_children():
		if node is Strike:return node
	return null

func _initialize()->void:
	await process_frame
	if "--qa" not in OS.get_cmdline_user_args():quit(1);return
	ui=load("res://scenes/main.tscn").instantiate()
	root.add_child(ui)
	Save.prefix="user://qa17_fifteen_"
	ui.prefs.lang=0
	ui.prefs.speed=0
	ui.prefs.look=0
	ui.prefs.scale=1.0
	ui.prefs.sound=0
	ui.prefs.music=0
	ui.prefs.reduced=false
	ui.prefs.particles=true
	ui.prefs.flash=true
	ui.prefs.tray3d=true
	ui.render()
	await snap("menu")
	await click(Vector2(1430,979))
	await create_timer(.54).timeout
	verify(ui.page=="hall" and ui.hall.eyes_on=="hall","room tour")
	await snap("hall")
	await key(KEY_RIGHT)
	verify(ui.hall.eyes_on=="shelf10","tour next")
	await key(KEY_LEFT)
	await key(KEY_ESCAPE)
	verify(ui.page=="menu","return to menu")
	ui.launch(game(5,"boss",[67,82]))
	ui.s.chips=20
	ui.r.roll(false,[5,5,5,1,3])
	ui.render()
	await create_timer(.45).timeout
	await snap("table")
	var before:Dictionary=ui.s.duplicate(true)
	var pawn=ui.hall.cast[0]
	var point:Vector2=ui.hall.camera.unproject_position(pawn.neutral.origin)
	verify(point.distance_to(Vector2(552,258)*Vector2(ui.hall_view.size)/Vector2(1920,1080))<1,"3D actor and hit test")
	await key(KEY_UP)
	await create_timer(.4).timeout
	await snap("shelf")
	await key(KEY_DOWN)
	await key(KEY_T)
	await create_timer(.4).timeout
	await snap("trophies")
	await key(KEY_ESCAPE)
	await key(KEY_L)
	await key(KEY_L)
	verify(ui.page=="round" and ui.s==before,"room navigation leaves run unchanged")
	await create_timer(.4).timeout
	ui.launch(game(2,"pack"))
	ui.render()
	await create_timer(.4).timeout
	await snap("pack")
	verify(ui.hall.cast.size()==2,"two enemies")
	await click(Vector2(987,249))
	verify(ui.s.fight.pick==1 and ui.hall.cast[1].hostile,"target using 3D figure")
	ui.prefs.reduced=true
	ui.render()
	var still:Transform3D=ui.hall.cast[1].transform
	await create_timer(.14).timeout
	verify(still==ui.hall.cast[1].transform and not ui.hall.moving and not ui.hall.dust.visible,"reduced freezes figures")
	await key(KEY_UP)
	verify(not ui.hall.animating and not ui.pan,"instant camera")
	await key(KEY_ESCAPE)
	ui.prefs.reduced=false
	ui.prefs.tray3d=false
	ui.render()
	verify(ui.hall_image==null and not ui.hall.is_processing() and ui.portraits[0].visible,"2D fallback")
	await snap("classic")
	ui.prefs.tray3d=true
	ui.prefs.shake=true
	var combos=[[[67,82],Strike.Kind.GOLD,"gold"],[[84,85],Strike.Kind.FIRE,"fire"],[[90,91],Strike.Kind.VOID,"void"],[[68,80],Strike.Kind.ARC,"arc"],[[66,86],Strike.Kind.PRECISION,"eye"],[[88,89],Strike.Kind.TRICK,"trick"],[[64,79],Strike.Kind.WIND,"wind"]]
	for entry in combos:
		ui.launch(game(5,"boss",entry[0]))
		ui.s.chips=20
		ui.s.bolts=2
		ui.s.cheated=true
		ui.s.series=3
		ui.r.roll(false,[0,1,2,3,5] if entry[2]=="eye" else [5,5,5,1,3])
		ui.render()
		var prediction:Dictionary=ui.r.forecast()
		var rolls:int=ui.s.stats.rolls
		ui.last_action=-1000
		await key(KEY_ENTER)
		var effect=find_strike()
		verify(effect!=null and effect.kind==entry[1],"attack "+entry[2])
		verify(ui.layer.has_node("Tally") and ui.busy,"tally during attack")
		if entry[2]=="gold":
			await create_timer(.035).timeout
			await snap("coins")
			var clash=ui.layer.get_node_or_null("Clash")
			# Boss finishers stretch the timeline. Check the first actual contact frame.
			while ui.busy and is_instance_valid(clash) and not clash.touched:
				await process_frame
			verify(ui.busy and is_instance_valid(clash) and clash.touched,"contact during strike")
			verify(ui.hall.cast[0].recoil>0.,"enemy recoils")
			verify(ui.health_bars[0][0].text.begins_with(ui.form(prediction.hp[0])+" "),"HP at impact")
			await snap("hit")
		await key(KEY_TAB)
		await process_frame
		await process_frame
		verify(not ui.busy and ui.s.stats.rolls==rolls and ui.s.bank==prediction.bank and ui.s.stats.hands.reduce(func(a,b):return a+b,0)==1,"one settlement "+entry[2])
	ui.prefs.flash=false
	ui.prefs.shake=false
	ui.prefs.particles=false
	ui.prefs.lang=1
	ui.launch(game(5,"boss"))
	ui.r.roll(false,[0,0,0,0,0])
	ui.render()
	var predicted=ui.r.forecast()
	ui.last_action=-1000
	await key(KEY_ENTER)
	await create_timer(.235).timeout
	verify(find_strike()==null and ui.hall.kick==0 and not ui.hall.dust.visible,"optional effects off")
	await snap("rare")
	await create_timer(.43).timeout
	verify(not ui.busy and ui.s.bank==predicted.bank,"rare hand automatic finish")
	print("screens15 ",checks," checks, ",bad," failures")
	ui.queue_free()
	await process_frame
	quit(1 if bad else 0)
