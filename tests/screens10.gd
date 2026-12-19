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
	root.get_texture().get_image().save_png("res://.tools/ten_"+name+".png")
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
	Save.prefix="user://qa17_table_"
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
	var boss:=game(5,"boss")
	boss.roll(false,[0,1,2,3,4])
	ui.launch(boss)
	await snap("table")
	var before:Dictionary=ui.s.duplicate(true)
	for face in range(1,7):
		for i in 5:
			var rot:Basis=ui.tray.attitude(i,face)
			verify((rot*ui.tray.TOPS[face]).is_equal_approx(Vector3.UP),"top %d"%face)
	for i in 5:
		verify(ui.tray.bodies[i].visible,"visible die")
		var pos:Vector2=ui.tray_view.get_camera_3d().unproject_position(ui.tray.bodies[i].position)+ui.tray.ORIGIN
		verify(pos.distance_to(ui.die_nodes[i].position+Vector2(84,84))<12,"projected hitbox "+str(pos))
	await key(KEY_UP)
	verify(ui.page=="shelf10","guide opens")
	await create_timer(.23).timeout
	await snap("shelf")
	await key(KEY_1)
	verify(ui.page=="shelf10" and ui.s==before,"no buying or RNG")
	await key(KEY_DOWN)
	verify(ui.page=="round" and ui.s==before,"return")
	await key(KEY_LEFT)
	verify(ui.page=="combos","pan left")
	await key(KEY_DOWN)
	await key(KEY_RIGHT)
	verify(ui.page=="dice","pan right")
	await key(KEY_DOWN)
	await key(KEY_2)
	await create_timer(.25).timeout
	await snap("held")
	verify(ui.s.held==2,"hold")
	var resting:Transform3D=ui.tray.bodies[1].transform
	ui.last_action=-1000
	await key(KEY_SPACE)
	await create_timer(.115).timeout
	await snap("roll")
	verify(ui.tray.bodies[1].transform==resting,"hold stationary")
	await create_timer(.68).timeout
	verify(not ui.busy and ui.tray.idle,"settled")
	for id in [23,11,8]:
		var strike_game:=game(5,"boss")
		strike_game.s.dice[0].trait_id=id
		strike_game.s.fight.block=30.
		strike_game.roll(false,[2,2,2,4,4] if id!=8 else [2,2,2,2,4])
		ui.launch(strike_game)
		var forecast:=strike_game.forecast()
		ui.last_action=-1000
		await key(KEY_ENTER)
		await create_timer(.103).timeout
		await snap("hit"+str(id))
		await create_timer(.55).timeout
		verify(not ui.busy and ui.s.bank==forecast.bank and ui.s.banks==1,"one impact "+str(id))
	var edge:=Run.new("EDGE",0,{},0,3)
	edge.s.stage=5
	edge.start(0)
	edge.roll(false,[1,2,3,4,5])
	ui.launch(edge)
	await key(KEY_Z)
	verify(edge.s.fight.wager==0 and edge.forecast().matched==0 and edge.forecast().bank>=edge.s.target,"last chance damage")
	await snap("wager")
	await key(KEY_X)
	verify(edge.s.fight.wager==1 and not edge.forecast().prize,"no payout for failed attack")
	await click(Vector2(1281,241))
	verify(edge.s.fight.wager==2,"mouse picks third")
	var warning:=game(5,"boss")
	warning.roll(false,[3,3,3,1,5])
	warning.bank()
	warning.s.bolts=2
	warning.roll(false,[2,2,1,3,4])
	warning.toggle(0)
	warning.toggle(1)
	ui.launch(warning)
	await snap("odds")
	verify(ui.layer.get_children().any(func(n):return n.has_meta("odds") and n.text.contains("%") and n.text.contains("−")),"loss display")
	var fast:=game(1,"fight")
	for die in fast.s.dice:die.faces.fill(1)
	ui.launch(fast)
	ui.last_action=-1000
	await key(KEY_SPACE)
	await key(KEY_ENTER)
	await key(KEY_UP)
	await key(KEY_TAB)
	await process_frame
	verify(not ui.busy and ui.page=="shelf10" and fast.s.stats.rolls==1 and fast.s.banks==0,"skip, only safe command queued")
	await key(KEY_DOWN)
	ui.last_action=-1000
	await key(KEY_ENTER)
	await key(KEY_UP)
	await key(KEY_TAB)
	await process_frame
	verify(not ui.busy and ui.page=="reward" and fast.s.banks==1,"no automatic reward")
	await create_timer(.48).timeout
	verify(fast.s.banks==1 and ui.page=="reward","cancelled FX cannot repeat action")
	ui.prefs.tray3d=false
	var classic:=game(1,"fight")
	classic.roll(false,[1,1,1,4,0])
	ui.launch(classic)
	verify(ui.tray_image==null and ui.die_nodes[0].visible,"classic mode")
	await snap("classic")
	ui.prefs.tray3d=true
	ui.prefs.reduced=true
	var trial:=game(1,"fight")
	trial.s.tries=11
	trial.s.target=120600.
	trial.s.fight.hp=[120600.]
	trial.s.fight.maxhp=[120600.]
	for die in trial.s.dice:die.faces.fill(1)
	ui.launch(trial)
	for turn in 10:
		ui.last_action=-1000
		await key(KEY_SPACE)
		verify(ui.r.choosing() and ui.tray.idle and ui.s.stats.rolls==turn+1,"throw %d"%turn)
		var mat:ShaderMaterial=ui.tray.bodies[0].material_override
		verify(mat.get_shader_parameter("faces_a")==Vector3.ONE and mat.get_shader_parameter("faces_b")==Vector3.ONE,"upgraded faces")
		var streams:Dictionary=ui.s.streams.duplicate()
		await key(KEY_UP)
		verify(ui.page=="shelf10" and not ui.pan,"instant shelf")
		await key(KEY_ESCAPE if turn%2 else KEY_DOWN)
		verify(ui.page=="round" and ui.s.streams==streams,"no redraw")
		ui.last_action=-1000
		await key(KEY_ENTER)
		verify(ui.s.banks==turn+1,"bank %d"%turn)
	verify(ui.page=="reward","tenth attack")
	await key(KEY_UP)
	verify(ui.page=="shop","actual shop")
	ui.s.chips=99
	ui.render()
	await snap("shop")
	var store:Dictionary=ui.s.duplicate(true)
	await key(KEY_B)
	verify(ui.page=="styles" and ui.path_pick==-1,"style display")
	await key(KEY_2)
	await snap("styles")
	verify(ui.s==store and ui.path_pick==1,"view selection freely")
	await key(KEY_ESCAPE)
	verify(ui.page=="shop" and ui.s==store,"cancel style")
	var wallet:int=ui.s.chips
	var price:int=ui.s.goods[0].price
	await key(KEY_RIGHT)
	var owner:=root.gui_get_focus_owner()
	verify(owner!=null and owner.get_meta("slot",-1)==0,"keyboard focus")
	await key(KEY_ENTER)
	verify(ui.page=="offer" and ui.s.chips==wallet,"first enter inspects")
	var repeat:=InputEventKey.new()
	repeat.keycode=KEY_ENTER
	repeat.echo=true
	repeat.pressed=true
	Input.parse_input_event(repeat)
	await process_frame
	verify(ui.page=="offer" and ui.s.chips==wallet,"no auto purchase")
	await key(KEY_ENTER)
	verify(ui.page=="shop" and ui.s.chips==wallet-price and ui.s.goods[0].sold and ui.s.stats.buys==1,"one purchase")
	await key(KEY_DOWN)
	await key(KEY_ENTER)
	verify(ui.page=="map" and ui.s.stage==2,"leave by keyboard")
	var buyer:=game(1,"fight")
	Run.M.generate(buyer.s)
	buyer.s.chips=20
	ui.launch(buyer)
	await key(KEY_B)
	await key(KEY_LEFT)
	await key(KEY_ENTER)
	verify(ui.page=="shop" and ui.s.active==[65] and ui.s.stats.buys==1,"path confirmed")
	await key(KEY_B)
	verify(ui.page=="shop","path closed")
	ui.prefs.lang=1
	ui.prefs.scale=1.15
	ui.launch(game(3,"cache"))
	await snap("chest")
	await key(KEY_1)
	verify(ui.page=="shop" and ui.s.active==[66],"chest still immediate")
	ui.queue_free()
	await create_timer(.4).timeout
	print("Screens10 ",checks," checks, ",bad," failures")
	quit(int(bad>0))
