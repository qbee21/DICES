extends "res://tests/screens15.gd"

func workshop()->void:
	var run:=game(3,"fight")
	Run.M.generate(run.s,"workshop")
	run.s.dice[1].trait_id=11
	run.s.dice[3].etch[3]=3
	ui.launch(run)
	var streams:Dictionary=ui.s.streams.duplicate()
	await snap("cup_workshop")
	for i in 5:
		var hits:Array=ui.buttons.filter(func(b):return b.get_meta("cup_die",-1)==i)
		verify(hits.size()==1,"one target per die")
		if not hits:break
		await click(hits[0].get_rect().get_center())
		verify(ui.page=="dice" and ui.lens_die==i,"inspect die %d"%i)
		if ui.page=="dice":ui.back()
		await process_frame
	verify(ui.s.streams==streams,"inspection spends no random draws")

func outcome(run:Run)->Array:
	var copy:=Run.new("",0,run.s.duplicate(true))
	var result:=[copy.s.faces.duplicate(),copy.preview.mask,copy.total(),copy.forecast(),copy.s.streams.duplicate()]
	copy.toggle(0)
	verify(copy.roll(),"another roll")
	result.append(copy.s.values)
	result.append(copy.s.streams)
	return result

func check_frames(three_d:bool)->void:
	var count:int=ui.s.values.size()
	var values:Array=ui.r.preview.resolved
	for t in [.20,.40,.56]:
		ui.cup_frame(t,values)
		var outside:=0
		for i in count:
			var released:bool=ui.tray.bodies[i].visible if three_d else ui.die_nodes[i].visible
			verify(released!=ui.opening_cup.cup.dice[i].visible,"one die across rim")
			if three_d:verify(ui.tray.shadows[i].visible==released,"shadow follows die")
			if released:outside+=1
		verify((outside==0 if t<.34 else (outside==count if t>.47 else outside>0 and outside<count)),"staggered launch")

func throw_test(three_d:bool)->void:
	ui.prefs.tray3d=three_d
	var run:=game(1,"fight")
	if not three_d:run.s.rule=2
	# Guarantee two pairs on the first roll only. Leave other sides free for the reroll.
	var probe:=run.s.duplicate(true)
	for i in (5 if three_d else 4):
		var side:=Run.D.rand(probe,"dice",6)
		run.s.dice[i].faces[side]=[1,1,2,2,5][i]
	ui.launch(run)
	ui.go("pause")
	ui.back()
	verify(ui.opening_cup!=null and not ui.die_nodes and not ui.tray_image,"waiting for first throw")
	var saved:=Save.read("run.dat")
	await snap("cup_ready" if three_d else "cup_flat")
	var normal:Array=[]
	for mode in ["full","skip","reduced","instant"]:
		ui.prefs.reduced=mode=="reduced"
		ui.prefs.speed=2 if mode=="instant" else 0
		ui.launch(Run.new("",0,saved.duplicate(true)))
		ui.last_action=-1000
		ui.dispatch("roll")
		if mode in ["full","skip"]:
			verify(ui.busy,"playing")
			ui.dispatch("roll")
			if mode=="skip":
				check_frames(three_d)
				await key(KEY_TAB)
				await process_frame
			else:
				if three_d:
					await create_timer(.14).timeout
					await snap("cup_grip")
					await create_timer(.225).timeout
					await snap("cup_flight")
				while ui.busy:await process_frame
		verify(not ui.busy and ui.s.side.rolls==1 and not ui.opening_cup,"committed once "+mode)
		verify(ui.die_nodes.size()==(5 if three_d else 4),"correct count")
		verify(ui.r.preview.mask==15,"only two pairs score")
		if mode=="full":
			normal=outcome(ui.r)
			if three_d:await snap("cup_settled")
		else:verify(outcome(ui.r)==normal,"same score and follow-up "+mode)
		ui.launch(Run.new("",0,Save.read("run.dat")))
		verify(not ui.opening_cup and ui.r.choosing(),"reload doesn't repeat")
	ui.prefs.speed=0

func _initialize()->void:
	if "--qa" not in OS.get_cmdline_user_args():quit(1);return
	await process_frame
	ui=load("res://scenes/main.tscn").instantiate()
	root.add_child(ui)
	Save.prefix="user://qa_cup_"
	ui.prefs.merge({"lang":0,"speed":0,"music":0,"sound":0,"scale":1.,"look":0,"tray3d":true,"reduced":false},true)
	ui.toss.rng.seed=177
	await workshop()
	await throw_test(true)
	await throw_test(false)
	ui.queue_free()
	await process_frame
	print("ScreensCup ",checks," checks, ",bad," failures")
	quit(int(bad>0))
