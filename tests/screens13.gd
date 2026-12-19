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
	root.get_texture().get_image().save_png("res://.tools/thirteen_"+name+".png")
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
	Save.prefix="user://qa17_thirteen_"
	ui.prefs.lang=0
	ui.prefs.speed=0
	ui.prefs.look=0
	ui.prefs.scale=1.0
	ui.prefs.sound=0
	ui.prefs.music=0
	ui.prefs.reduced=false
	ui.prefs.particles=true
	ui.prefs.flash=true
	var r:=game(5,"boss",[64,79,66,86,67])
	r.s.owned=r.s.active.duplicate()
	r.s.chips=40
	Run.M.generate(r.s)
	ui.launch(r)
	ui.render()
	await snap("market")
	var id:int=r.s.goods[4].id
	await key(KEY_5)
	verify(ui.page=="offer" and not r.s.ranks,"upgrade preview")
	await snap("rank")
	await key(KEY_ENTER)
	verify(ui.page=="shop" and r.s.ranks.get(id)==2,"upgrade confirmed")
	await snap("done")
	ui.dispatch("links")
	await snap("first")
	await key(KEY_RIGHT)
	verify(ui.offset==5,"next set page")
	await snap("links")
	await key(KEY_LEFT)
	verify(ui.offset==0,"previous set page")
	await key(KEY_ESCAPE)
	ui.prefs.lang=1
	ui.prefs.scale=1.15
	r.s.goods[0]={"kind":"r","id":91,"price":12,"choices":[],"sold":false}
	ui.render()
	await key(KEY_1)
	verify(ui.page=="offer","curse inspected")
	await snap("curse")
	await key(KEY_ESCAPE)
	ui.dispatch("links")
	await key(KEY_RIGHT)
	await snap("en")
	ui.queue_free()
	await create_timer(.3).timeout
	print("Screens13 ",checks," checks, ",bad," failures")
	quit(int(bad>0))
