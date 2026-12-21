extends "res://tests/screens15.gd"

const Passage=preload("res://scripts/ui/passage23.gd")

func _initialize()->void:
	if "--qa" not in OS.get_cmdline_user_args():quit(1);return
	await process_frame
	ui=load("res://scenes/main.tscn").instantiate()
	root.add_child(ui)
	Save.prefix="user://qa23_passage_"
	ui.prefs.merge({"speed":0,"sound":0,"music":0,"tray3d":false,"particles":true,"flash":true,"reduced":false},true)
	ui.launch(game(5,"boss"))
	var before:Dictionary=ui.s.duplicate(true)
	var count:int=ui.layer.get_child_count()
	var data:={"icon":"r63","start":Vector2(760,475),"end":Vector2(178,215)}
	for action in Passage.TIMES:
		Passage.play(ui,action,data)
		var fx=ui.layer.get_child(-1)
		verify(fx is Passage and fx.kind==action,"attached "+action)
		fx.set_process(false)
		fx._process(fx.duration*.55)
		if DisplayServer.get_name()!="headless":
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("res://.tools/passage23_"+action+".png")
		if action=="boss":
			var keypress:=InputEventKey.new()
			keypress.keycode=KEY_TAB
			keypress.pressed=true
			fx._input(keypress)
			verify(not fx.visible,"skipped immediately")
		else:fx._process(fx.duration)
		verify(fx.is_queued_for_deletion(),"cleanup "+action)
	verify(before==ui.s,"run unchanged by transitions")
	await process_frame
	verify(ui.layer.get_child_count()==count,"no residual drawings")
	ui.prefs.reduced=true
	Passage.play(ui,"boss")
	ui.prefs.reduced=false
	ui.prefs.speed=2
	Passage.play(ui,"reward")
	verify(ui.layer.get_child_count()==count,"instant and reduced motion")
	ui.prefs.merge({"speed":1,"particles":false,"flash":false},true)
	Passage.play(ui,"reward")
	var fast=ui.layer.get_child(-1)
	verify(not fast.flash and not fast.particles and fast.duration<Passage.TIMES.reward,"fast and quiet")
	ui.render()
	verify(not fast.is_inside_tree(),"retired with room")
	ui.queue_free()
	await process_frame
	print("passage23 ",checks," checks, ",bad," failures")
	quit(1 if bad else 0)
