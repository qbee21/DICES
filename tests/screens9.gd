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
	root.get_texture().get_image().save_png("res://.tools/nine_"+name+".png")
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
	Save.prefix="user://qa17_trade_"
	ui.prefs.lang=0
	ui.prefs.speed=0
	ui.prefs.look=0
	ui.prefs.scale=1.0
	ui.prefs.sound=0
	ui.prefs.music=0
	ui.prefs.reduced=false
	ui.prefs.particles=true
	ui.prefs.flash=true
	ui.launch(game(3,"cache"))
	ui.render()
	await snap("chest")
	var seeds:Dictionary=ui.s.streams.duplicate()
	await click(Vector2(687,424))
	verify(ui.tooltip.visible and ui.tiptext.text.contains(ui.item("r66","example")) and not ui.s.active,"info hover and click safe")
	await snap("tip")
	await key(KEY_1)
	verify(ui.page=="shop" and ui.s.active==[66] and ui.s.levels[0]==2,"instant first card")
	await key(KEY_2)
	verify(ui.s.active==[66] and ui.s.streams==seeds,"single reward")
	await snap("taken")
	ui.launch(game(3,"cache"))
	await click(Vector2(951,555))
	verify(ui.page=="shop" and ui.s.active==[67] and ui.s.levels[3]==2,"card click")
	var rare:=game(1,"fight")
	Run.M.generate(rare.s,"rare")
	ui.launch(rare)
	await snap("rare")
	await click(Vector2(945,812))
	verify(ui.page=="shop" and ui.s.active==[ui.s.goods[0].id],"take button")
	var market:=game(1,"fight")
	market.s.chips=99
	Run.M.generate(market.s)
	ui.launch(market)
	await key(KEY_1)
	verify(ui.page=="offer" and ui.s.chips==99,"shop confirmation")
	var win:=game(1,"fight")
	win.roll(false,[0,0,0,0,0])
	win.bank()
	win.s.route.room="altar"
	ui.launch(win)
	verify(ui.page=="reward" and ui.buttons.all(func(b):return not b.text.contains("↑")),"clean reward")
	await snap("altar")
	var med:=game(3,"pack")
	med.tactic("target",1)
	med.roll(false,[3,3,3,1,5])
	ui.launch(med)
	await snap("medic")
	var bomb:=game(4,"pack")
	bomb.bust()
	bomb.roll(false,[3,3,3,1,5])
	ui.launch(bomb)
	await snap("bomb")
	var boss:=game(5,"boss")
	boss.roll(false,[5,5,1,3,0])
	ui.launch(boss)
	await snap("boss")
	var before:Dictionary=boss.s.duplicate(true)
	await key(KEY_F)
	verify(ui.page=="exchange9" and before==boss.s,"preview")
	await snap("swap")
	await key(KEY_ESCAPE)
	verify(ui.page=="round" and before==boss.s,"cancel")
	await key(KEY_F)
	await key(KEY_3)
	verify(ui.page=="round" and boss.s.fight.exchanged and boss.preview.id==4,"trade")
	await snap("traded")
	ui.prefs.lang=1
	ui.prefs.scale=1.15
	ui.launch(game(3,"cache"))
	await process_frame
	await click(Vector2(1571,424))
	await snap("en")
	verify(ui.tooltip.visible and ui.tiptext.text.contains(ui.item("r68","example")),"English tooltip")
	# The longest localized examples must fit at the largest text setting too.
	for lang in 2:
		ui.prefs.lang=lang
		for i in range(1,Run.Builds.LAST+1):
			var id:="r"+str(i)
			ui.show_tip(ui.buttons[0],ui.item(id)+"\n"+ui.item(id,"example"))
			verify(ui.tiptext.get_visible_line_count()==ui.tiptext.get_line_count(),"fits "+id+" lang "+str(lang))
	ui.queue_free()
	await create_timer(.3).timeout
	print("Screens9 ",checks," checks, ",bad," failures")
	quit(int(bad>0))
