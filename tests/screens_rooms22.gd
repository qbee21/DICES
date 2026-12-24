extends "res://tests/screens15.gd"

const Face=preload("res://scripts/ui/menu_face.gd")

func check_room(art:String,slots:int=0)->void:
	var background=ui.layer.get_child(0)
	verify(background is TextureRect and background.texture==load("res://assets/block/"+art+".png"),ui.page+" backdrop")
	var buttons:Array=ui.layer.find_children("*","Button",true,false)
	verify(not buttons.is_empty() and buttons.all(func(b):
		return b.get_children().all(func(n):return n.get_script()!=Face)
	),ui.page+" keeps ordinary labels")
	verify(buttons.filter(func(b):return b.has_meta("slot")).size()==slots,ui.page+" offer count")

func _initialize()->void:
	if "--qa" not in OS.get_cmdline_user_args():quit(1);return
	await process_frame
	ui=load("res://scenes/main.tscn").instantiate()
	root.add_child(ui)
	Save.prefix="user://qa22_rooms_"
	ui.prefs.merge({"lang":0,"speed":2,"music":0,"sound":0,"scale":1.,"tray3d":true},true)
	ui.restored={}
	ui.render()
	verify(ui.buttons.all(func(b):return b.get_child(0).get_script()==Face),"layered menu captions")
	for id in ["new","journal","options","drills20","gallery18"]:
		ui.dispatch(id,22 if id=="gallery18" else 0)
		check_room("court")
		ui.to_menu()
	ui.launch(Run.new("SAMPLE"))
	var before:Dictionary=ui.s.duplicate(true)
	ui.render()
	verify(ui.s==before,"map redraw leaves the run untouched")
	check_room("court")
	ui.dispatch("pause")
	check_room("court")
	ui.back()
	ui.launch(game(3,"cache"))
	check_room("shop",3)
	ui.prefs.merge({"lang":1,"scale":1.15,"tray3d":false},true)
	var market:=game(3,"fight",[66,67,68,72,74])
	market.s.chips=40
	Run.M.generate(market.s)
	ui.launch(market)
	check_room("shop",5)
	ui.dispatch("claim",0)
	check_room("shop")
	var smith:=Run.new("TEMPER")
	Run.Rooms.enter(smith.s,"grandforge")
	ui.launch(smith)
	check_room("shop")
	for icon in ["m25","r68","chip","altar"]:
		verify(ui.icon_texture(icon).resource_path=="res://assets/block/"+("items/" if icon in Run.D.items else "icons/")+icon+".svg","sticker for "+icon)
	print("screens_rooms22 ",checks," checks, ",bad," failures")
	ui.queue_free()
	await process_frame
	quit(1 if bad else 0)
