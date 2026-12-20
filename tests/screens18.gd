extends "res://tests/screens15.gd"

func snap(name:String)->void:
	await process_frame
	if DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.tools/eighteen_"+name+".png")

func pointer(pt:Vector2,button:int,pressed:bool)->void:
	var mv:=InputEventMouseMotion.new()
	mv.position=root.get_final_transform()*pt
	Input.parse_input_event(mv)
	await process_frame
	var ev:=InputEventMouseButton.new()
	ev.button_index=button
	ev.pressed=pressed
	ev.position=mv.position
	Input.parse_input_event(ev)
	await process_frame

func still()->void:
	await create_timer(.30).timeout

func inspect18()->void:
	ui.dispatch("gallery18",22)
	await still()
	await snap("gallery")
	verify(ui.page=="gallery18" and ui.lens_die==22 and ui.lens.body.mesh!=null,"gallery at menu")
	var pt:=Vector2(424,479)
	var new_side:int=ui.lens.face_at(Vector2(339,291))
	verify(new_side==ui.lens_face,"click ray")
	var initial:Basis=ui.lens.body.basis
	await pointer(pt,MOUSE_BUTTON_LEFT,true)
	var mv:=InputEventMouseMotion.new()
	mv.position=root.get_final_transform()*(pt+Vector2(161,110))
	mv.relative=Vector2(161,110)
	mv.button_mask=MOUSE_BUTTON_MASK_LEFT
	Input.parse_input_event(mv)
	await process_frame
	await pointer(pt+Vector2(161,110),MOUSE_BUTTON_LEFT,false)
	verify(not initial.is_equal_approx(ui.lens.body.basis),"drag to spin")
	await click(pt)
	await still()
	verify(ui.lens.face_at(ui.lens.size*.5)==ui.lens_face,"snap after click")
	await pointer(pt,MOUSE_BUTTON_WHEEL_UP,true)
	await pointer(pt,MOUSE_BUTTON_WHEEL_UP,false)
	verify(ui.lens.zoom>1.,"scroll to zoom")
	await key(KEY_3)
	await key(KEY_SPACE)
	await key(KEY_RIGHT)
	verify(ui.lens_face==2 and ui.lens_mark==1 and ui.lens_die==23,"sample, zoom, switch")
	await key(KEY_ESCAPE)
	verify(ui.page=="menu" and not ui.s,"sample without a run")
	ui.dispatch("options")
	ui.dispatch("setting","materials")
	verify(ui.prefs.materials==0,"low")
	ui.dispatch("setting","materials")
	ui.dispatch("setting","materials")
	ui.dispatch("setting","reflections")
	verify(ui.prefs.materials==2 and not ui.prefs.reflections,"independent reflections")
	await snap("quality")
	ui.dispatch("setting","reflections")
	ui.back()

func combat18()->void:
	var r:=game(5,"boss")
	for i in 5:
		var d:Dictionary=r.s.dice[i]
		d.trait_id=[8,16,23,22,25][i]
		d.etch[i]=[2,3,4,0,6][i]
	r.s.dice[2].bonus[2]=30
	r.s.dice[2].faces=[1,3,3,3,5,6]
	r.s.dice[2].etch=[4,2,6,0,0,11]
	r.s.dice[2].fused=10
	r.roll(false,[0,0,2,2,2])
	ui.launch(r)
	ui.notice.hide()
	await still()
	var copy:Dictionary=r.s.duplicate(true)
	verify(r.preview.has("resonance"),"in-hand bonus")
	await snap("table")
	var p:Vector2=ui.toss.centers[2]
	await pointer(p,MOUSE_BUTTON_RIGHT,true)
	await pointer(p,MOUSE_BUTTON_RIGHT,false)
	await still()
	verify(ui.page=="dice" and ui.lens_die==2 and ui.lens_face==2,"inspect physical die")
	await snap("inspect")
	await click(Vector2(1740,535))
	await still()
	verify(ui.lens_face==5 and ui.lens.face_at(ui.lens.size*.5)==5,"tile snap")
	await key(KEY_RIGHT)
	verify(ui.lens_die==3,"switch dice")
	ui.dispatch("gallery18",24)
	await key(KEY_RIGHT)
	await key(KEY_ESCAPE)
	verify(ui.page=="dice" and ui.lens_die==3,"nested gallery return")
	ui.prefs.lang=1
	ui.prefs.scale=1.15
	ui.render()
	await snap("inspect_en")
	ui.prefs.tray3d=false
	ui.render()
	await snap("flat")
	verify(ui.lens.body==null,"no 3D viewport in classic")
	ui.prefs.tray3d=true
	ui.prefs.lang=0
	ui.prefs.scale=1.
	await key(KEY_DOWN)
	verify(ui.page=="round" and r.s==copy,"inspection is read-only")
	ui.last_action=-1000
	ui.dispatch("bank")
	await key(KEY_TAB)
	await create_timer(.11).timeout
	verify(r.s.banks==1 and not ui.busy,"one action")

func effects18()->void:
	ui.prefs.flash=true
	for entry in [[2,[1,1,2,3,5],1],[3,[1,1,2,2,5],2],[4,[1,1,1,2,5],1],[5,[4,1,0,3,2],1],[6,[1,1,2,2,2],3],[7,[1,1,1,1,2],0],[8,[2,2,2,2,2],0],[-1,[0,1,2,3,4],0]]:
		var r:=game(20,"boss")
		r.roll(false,entry[1])
		ui.launch(r)
		ui.notice.hide()
		ui.last_action=-1000
		var hot:bool=entry[0]==-1
		var old:Array=ui.toss.centers.duplicate()
		ui.dispatch("hot" if hot else "bank")
		var found:=false
		for node in ui.layer.get_children():
			if node.get_script()==preload("res://scripts/ui/combo_fx.gd"):
				found=true
				verify(node.hot==hot and node.paths.size()==entry[2],"links "+str(entry[0]))
				verify(node.points==old if hot else node.combo==entry[0],"hand "+str(entry[0]))
				if entry[0]==5:verify(node.points[0]==old[2],"straight by value")
		verify(found,"effect "+str(entry[0]))
		if entry[0]==6:
			await create_timer(.11).timeout
			await snap("combo")
		await key(KEY_TAB)
		await create_timer(.10).timeout
		verify(not ui.busy,"skip "+str(entry[0]))

func preview18()->void:
	var r:=Run.new("BUY")
	var s:=r.s
	s.phase="shop"
	s.chips=40
	s.dice[1].trait_id=22
	s.goods=[{"kind":"face","id":0,"price":3,"sold":false},{"kind":"etch","id":2,"price":5,"sold":false}]
	ui.launch(r)
	ui.dispatch("offer",0)
	ui.dispatch("di",1)
	ui.dispatch("fi",2)
	ui.dispatch("value",6)
	var before:=s.duplicate(true)
	await click(Vector2(823,949))
	verify(ui.page=="dice" and ui.lens_copy.dice[1].faces[2]==6,"new face")
	await snap("compare")
	await key(KEY_SPACE)
	verify(not ui.lens_after and before==s,"compare current")
	await key(KEY_ESCAPE)
	verify(ui.page=="offer" and ui.di==1 and ui.fi==2 and ui.value==6 and before==s,"return to offer")
	ui.dispatch("confirm")
	verify(s.chips==37 and s.dice[1].faces[2]==6 and ui.page=="shop","actual purchase once")
	ui.dispatch("offer",1)
	ui.dispatch("di",1)
	ui.dispatch("preview18")
	verify(ui.lens_copy.dice[1].etch[0]==2 and not s.dice[1].etch[0],"etch preview")
	ui.back()
	ui.back()
	s.goods.append({"kind":"multi","id":0,"price":3,"sold":false})
	ui.dispatch("offer",2)
	ui.dispatch("value",5)
	ui.dispatch("preview18")
	verify(ui.page=="dice" and ui.lens_face==4 and ui.lens_copy.plus[5]==s.plus[5]+2,"focus improved value")
	ui.back()
	ui.back()
	Run.Rooms.enter(s,"forge")
	s.event.bonus=23
	ui.launch(r)
	ui.di=1
	ui.render()
	before=s.duplicate(true)
	await click(Vector2(938,934))
	verify(ui.page=="dice" and ui.lens_copy.dice[1].fused==23 and before==s,"forge preview")
	await snap("forge")
	ui.back()
	ui.dispatch("action",0)
	verify(s.event.done and s.dice[1].fused==23,"forge real action")

func benchmark18()->void:
	var r:=game(20,"boss")
	for i in 5:
		r.s.dice[i].trait_id=[14,18,22,23,25][i]
		r.s.dice[i].etch=[2,3,4,5,6,7]
	r.roll(false,[0,0,2,2,2])
	ui.launch(r)
	await still()
	var frame_times:=[]
	var start:=Time.get_ticks_usec()
	var prev:=start
	for i in 360:
		if i%45==0:ui.toss.throw_dice(i+1,5,0,r.s.dice)
		ui.tray.frame(float(i%45)/44.,r.preview.resolved,0)
		await process_frame
		await RenderingServer.frame_post_draw
		var now:=Time.get_ticks_usec()
		frame_times.append(now-prev)
		prev=now
	frame_times.sort()
	print("Bench18 ",root.size," 360 frames, mean FPS ",snappedf(360000000./(prev-start),.1)," p95 ms ",frame_times[341]/1000.)

func _initialize()->void:
	await process_frame
	if "--qa" not in OS.get_cmdline_user_args():quit(1);return
	ui=load("res://scenes/main.tscn").instantiate()
	root.add_child(ui)
	Save.prefix="user://qa18_display_"
	ui.prefs.merge({"lang":0,"speed":0,"sound":0,"music":0,"tray3d":true,"reduced":false,"scale":1.,"look":0,"particles":true,"materials":2,"reflections":true},true)
	if "--bench" in OS.get_cmdline_user_args() and DisplayServer.get_name()!="headless":
		await benchmark18()
	else:
		await inspect18()
		await combat18()
		await effects18()
		await preview18()
	print("Screens18 ",checks," checks, ",bad," failures")
	await create_timer(.45).timeout
	ui.queue_free()
	await process_frame
	quit(int(bad>0))
