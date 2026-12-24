extends SceneTree
var ui
var failed:=0
var count:=0
func verify(result:bool,what:String) -> void:
	count+=1
	if not result:
		print("FAIL ",what, " page=",ui.page)
		failed+=1
func mouse(pos:Vector2,pressed:bool) -> void:
	var event:=InputEventMouseButton.new()
	event.position=root.get_final_transform()*pos
	event.button_index=MOUSE_BUTTON_LEFT
	event.pressed=pressed
	Input.parse_input_event(event)
	await process_frame
	await process_frame
func move(pos:Vector2) -> void:
	var motion:=InputEventMouseMotion.new()
	motion.position=root.get_final_transform()*pos
	Input.parse_input_event(motion)
	await process_frame
	await process_frame
func click(x:int,y:int) -> void:
	var p:=Vector2(x,y)
	await move(p)
	await mouse(p,true)
	await mouse(p,false)
func key(code:int) -> void:
	for down in [true,false]:
		var event:=InputEventKey.new()
		event.keycode=code
		event.pressed=down
		Input.parse_input_event(event)
		await process_frame
func _initialize() -> void:
	await process_frame
	if not "--qa" in OS.get_cmdline_user_args():
		quit(1)
		return
	ui=load("res://scenes/main.tscn").instantiate()
	root.add_child(ui)
	ui.prefs.speed=0
	ui.prefs.sound=10
	ui.prefs.lang=0
	ui.prefs.reduced=false
	ui.render()
	await process_frame
	await click(280,542)
	verify(ui.page=="new","new")
	ui.seed_text="SAMPLE"
	await click(1440,840)
	verify(ui.page=="map","map")
	await click(1580,776)
	verify(ui.page=="round","node")
	await click(630,905)
	await key(KEY_ENTER)
	while ui.busy:await process_frame
	verify(ui.r.choosing() and ui.s.stats.rolls==1,"roll and guard")
	var origin:Vector2=ui.die_nodes[0].get_rect().get_center()
	await move(origin)
	await mouse(origin,true)
	await move(origin-Vector2(0,141))
	await mouse(origin-Vector2(0,141),false)
	verify(ui.s.held==1,"drag")
	await key(KEY_SPACE)
	await create_timer(0.65).timeout
	verify(ui.s.stats.rolls==2,"reroll")
	await key(KEY_ENTER)
	await create_timer(0.65).timeout
	verify(ui.s.tries==2,"bank")
	await key(KEY_F3)
	verify(ui.page=="debug","F3")
	ui.dbg.text="1 1 1 1 1"
	ui.dispatch("debug_cmd",6)
	verify(ui.r.preview.id==8,"debug five")
	await key(KEY_H)
	await create_timer(0.65).timeout
	verify(ui.s.hot==1 and ui.s.temp>=12060,"hot")
	await key(KEY_ENTER)
	await create_timer(0.65).timeout
	verify(ui.page=="reward","reward")
	await click(858,753)
	verify(ui.page=="shop","shop")
	ui.queue_free()
	await create_timer(0.25).timeout
	print("Input checks ",count," failures ",failed)
	quit(int(failed>0))
