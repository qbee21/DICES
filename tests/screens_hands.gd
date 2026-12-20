extends "res://tests/screens15.gd"

func check_groups(values:Array,expected:Array,rule:int=0,joker:int=-1)->void:
	var r:=game(5,"boss")
	r.s.rule=rule
	r.s.values=values
	r.s.faces=values.map(func(v):return v-1)
	r.s.joker=joker
	r.recalc()
	var state:=r.s.duplicate(true)
	var preview:=r.preview.duplicate(true)
	var hands:=Run.S.reveal_hands(r.s,r.preview)
	var masks:=hands.map(func(h):return h.mask)
	verify(masks==expected,"groups %s: %s"%[values,masks])
	verify(r.s==state and r.preview==preview,"read-only, including RNG")
	if hands:verify(hands.back()==preview,"winning mask and score")

func roll(values:Array)->void:
	var r:=game(5,"boss")
	var probe:=r.s.duplicate(true)
	for i in values.size():
		var side:=Run.D.rand(probe,"dice",6)
		var faces:Array=r.s.dice[i].faces
		faces[values[i]-1]=side+1
		faces[side]=values[i]
	ui.launch(r)
	ui.last_action=-10000
	ui.dispatch("roll")
	while ui.busy:await process_frame
	verify(ui.r.preview.resolved==values,"fixture rolled")

func reveal():
	return ui.layer.get_node_or_null("HandReveal")

func _initialize()->void:
	if "--qa" not in OS.get_cmdline_user_args():quit(1);return
	check_groups([2,2,3,4,6],[3])
	check_groups([2,3,2,3,6],[5,10,15])
	check_groups([2,2,2,3,3],[7,24,31])
	check_groups([2,2,2,2,2],[31])
	check_groups([1,2,3,4,5],[31])
	check_groups([2,2,1,6],[4,3],2)
	check_groups([2,2,1,4,6],[3],1)
	check_groups([2,2,3,3,6],[3,28,31],0,4)
	check_groups([1,5,4,2,2],[1,2,24])
	check_groups([2,3,4,6],[],2)
	var upgraded:=game(5,"boss")
	upgraded.s.levels[2]=6
	upgraded.s.dice[0].points=30
	upgraded.roll(false,[1,1,2,2,5])
	var hands:=Run.S.reveal_hands(upgraded.s,upgraded.preview)
	verify(hands.map(func(h):return h.mask)==[12,15,3],"upgrade can put a pair above two pairs")
	verify(hands[0].score==(10+75+6)*6 and hands.back().score==upgraded.preview.score,"real level and die bonuses")
	await process_frame
	ui=load("res://scenes/main.tscn").instantiate()
	root.add_child(ui)
	Save.prefix="user://qa_hands_"
	ui.prefs.merge({"lang":0,"sound":75,"music":0,"master":80,"speed":0,"scale":1.,
		"tray3d":true,"reduced":false,"particles":true,"flash":true},true)
	var chime:AudioStreamWAV=ui.sounds.foley.reveal()
	var peak:=0
	var pcm:=chime.data
	for i in range(0,pcm.size(),2):peak=maxi(peak,absi(pcm.decode_s16(i)))
	verify(peak>5000 and peak<32767 and chime.get_length()<.45,"audible cue, no clipping or overlap")
	await roll([2,3,2,3,6])
	var fx=reveal()
	verify(fx!=null and not ui.busy,"unblocked reveal")
	if not fx:quit(1);return
	verify(fx.seconds==.7 and fx.cards.size()==3,"0.7 seconds per group")
	var streams:Dictionary=ui.s.streams.duplicate()
	for i in 3:
		while is_instance_valid(fx) and (fx.step<i or fx.elapsed<.27):await process_frame
		verify(is_instance_valid(fx) and fx.step==i,"step %d"%i)
		if not is_instance_valid(fx):break
		verify(fx.cards[i].mask==[5,10,15][i],"outline mask")
		if DisplayServer.get_name()!="headless":
			verify(fx.cue!=null and fx.cue.stream==chime,"sound on reveal")
		await snap("reveal"+str(i))
	verify(fx.cards[2].points=="+"+ui.form(ui.r.preview.score),"actual score")
	await create_timer(.55).timeout
	verify(not reveal() and ui.s.streams==streams,"clean finish")
	ui.prefs.merge({"lang":1,"scale":1.15,"sound":0,"tray3d":false,"particles":false,"flash":false},true)
	await roll([4,4,4,4,4])
	fx=reveal()
	verify(fx.cards.size()==1 and not fx.cue and not fx.flash and not fx.particles,"muted 2D")
	await create_timer(.23).timeout
	await snap("reveal_flat")
	await key(KEY_TAB)
	verify(not reveal() and ui.r.choosing(),"skip does not change result")
	ui.prefs.speed=1
	await roll([2,2,3,4,6])
	verify(reveal().seconds==.45,"fast")
	ui.dispatch("bank")
	verify(ui.busy and not reveal().visible,"bank interrupts")
	await key(KEY_TAB)
	while ui.busy:await process_frame
	ui.prefs.merge({"sound":80,"speed":0,"lang":0},true)
	await roll([1,1,1,1,1])
	var cue:AudioStreamPlayer=reveal().cue
	verify(reveal().cards[0].title=="ТЫСЯЧА","special name")
	ui.toggle_die(0)
	verify(not reveal() and (not cue or not cue.playing),"hold clears the overlay and cue")
	ui.prefs.reduced=true
	await roll([2,2,3,4,6])
	verify(not reveal(),"reduced motion")
	ui.queue_free()
	await process_frame
	await process_frame
	print("Hand reveals ",checks," checks, ",bad," failures")
	quit(int(bad>0))
