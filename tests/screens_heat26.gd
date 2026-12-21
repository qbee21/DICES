extends "res://tests/screens15.gd"

func shift26(down:bool)->void:
	var event:=InputEventKey.new()
	event.keycode=KEY_SHIFT
	event.pressed=down
	Input.parse_input_event(event)
	await process_frame
	await process_frame

func _initialize()->void:
	if "--qa" not in OS.get_cmdline_user_args():quit(1);return
	await process_frame
	ui=load("res://scenes/main.tscn").instantiate()
	root.add_child(ui)
	Save.prefix="user://qa26_table_"
	ui.prefs.merge({"lang":0,"speed":1,"music":0,"sound":0,"scale":1.,"look":0,"tray3d":true,"reduced":false},true)
	ui.toss.rng.seed=177
	var r:=game(5,"boss",[140,141,143,144,38])
	for i in 5:r.s.dice[i].trait_id=[23,11,18,24,21][i]
	r.roll(false,[1,1,2,2,5])
	for i in 4:r.toggle(i)
	ui.launch(r)
	var saved:=r.s.duplicate(true)
	await shift26(true)
	await snap("forecast26")
	verify(ui.layer.get_node("Forecast26").visible,"shift preview")
	await shift26(false)
	verify(not ui.layer.get_node("Forecast26").visible,"shift release")
	await key(KEY_B)
	verify(ui.page=="wager26","open bet")
	await snap("wager26")
	await key(KEY_ESCAPE)
	verify(ui.page=="round" and r.s==saved,"cancel without RNG or gameplay change")
	# The only free die is guaranteed to complete a house in this test seed.
	var copy:=Run.new("",0,r.s.duplicate(true))
	var side:=Run.D.rand(copy.s,"dice",6)
	if side not in [1,2]:r.s.dice[4].faces[side]=2
	await click(Vector2(1300,843))
	verify(ui.page=="wager26","pointer bet")
	await key(KEY_ENTER)
	while ui.busy:await process_frame
	verify(r.last.get("wager26",false) and r.last.event=="bank" and r.s.banks==1,"one animated autostrike")
	r=game(15,"boss",[140,141,143,144,38])
	for i in 5:r.s.dice[i].trait_id=[23,11,18,24,21][i]
	r.roll(false,[1,1,2,2,1])
	for i in 8:r.roll(true,[1,1,2,2,1])
	ui.launch(r)
	await snap("overheat26")
	verify(ui.layer.get_children().any(func(n):return n.has_meta("overheat26")),"heat limit")
	var snapshot:=r.s.duplicate(true)
	await key(KEY_H)
	verify(snapshot==r.s,"hot shortcut blocked")
	await click(Vector2(1300,843))
	verify(ui.page=="extend26","extension confirmation")
	await key(KEY_ESCAPE)
	verify(snapshot==r.s,"no spend on cancellation")
	await click(Vector2(1600,399))
	verify(Run.Heat.value(r.s)==5 and r.can_roll(true),"cool action")
	for i in 3:r.roll(true,[1,1,2,2,1])
	ui.prefs.lang=1
	ui.prefs.scale=1.15
	ui.prefs.tray3d=false
	ui.render()
	await click(Vector2(1300,843))
	await snap("extension26")
	await click(Vector2(1140,786))
	verify(ui.page=="round" and r.s.tries==2 and r.can_roll(true),"confirmed extra slot")
	await snap("heat26_en")
	print("Table26 ",checks," checks, ",bad," failures")
	ui.queue_free()
	await process_frame
	await process_frame
	quit(int(bad>0))
