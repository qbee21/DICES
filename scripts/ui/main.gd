extends "res://scripts/ui/practice20.gd"

const ComboFX=preload("res://scripts/ui/combo_fx.gd")
const Ambience23=preload("res://scripts/ui/ambience23.gd")
const Passage23=preload("res://scripts/ui/passage23.gd")
var plate23:TextureRect
const Mixer=preload("res://scripts/audio/mixer.gd")
const Post=preload("res://assets/shaders/print.gdshader")
var post:ColorRect
var last_action:=0
var test_mode:=false
var previous_page:=""
var pause_at:=0
var toast_serial:=0
var pan:Tween
var animation_timer:SceneTreeTimer
var skip_animation:=false
var shelf_pending:=false
var lens_return:Array=[]

func _ready() -> void:
	get_window().title="BLOCK ROLLERS"
	theme=Theme.new()
	theme.default_font=HEAD
	theme.set_color("font_color","Label",CREAM)
	theme.set_stylebox("panel","Panel",skin(PANEL,INK,5,4))
	theme.set_stylebox("focus","Button",skin(Color.TRANSPARENT,SUN,6))
	for catalog in ["intents21","elites21","elements22","heat26","trunk","ascent_bosses"]:
		words.merge(JSON.parse_string(FileAccess.get_file_as_string("res://localization/"+catalog+".json")))
	words.merge(JSON.parse_string(FileAccess.get_file_as_string("res://localization/tactics19.json")))
	words.merge(JSON.parse_string(FileAccess.get_file_as_string("res://localization/rooms19.json")))
	test_mode=OS.has_feature("debug") and "--qa" in OS.get_cmdline_user_args()
	Save.prefix="user://qa21_" if test_mode else "user://v21_"
	profile.merge({"days":[],"ach":[]})
	var loaded:=Save.read("profile.dat")
	if not loaded and not test_mode:
		loaded=Save.legacy_profile()
	merge_profile(loaded)
	prefs.merge(profile.get("prefs",{}),true)
	restored=Save.read("run.dat")
	if restored.has("finished"): restored={}
	elif not restored and FileAccess.file_exists(Save.prefix+"run.dat"): error="recovery"
	sounds=Mixer.new()
	add_child(sounds)
	post=ColorRect.new()
	add_child(post)
	post.size=Vector2(1920,1080)
	post.mouse_filter=Control.MOUSE_FILTER_IGNORE
	post.z_index=80
	post.material=ShaderMaterial.new()
	post.material.shader=Post
	if not test_mode: display()
	render()

func display() -> void:
	if DisplayServer.get_name()=="headless": return
	var win:=get_window()
	win.mode=Window.MODE_FULLSCREEN if prefs.mode==1 else Window.MODE_WINDOWED
	win.borderless=prefs.mode==2
	if prefs.mode!=1:
		win.size=[Vector2i(1280,720),Vector2i(1600,900),Vector2i(1920,1080),Vector2i(2560,1440)][prefs.size]
		win.move_to_center()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if prefs.vsync else DisplayServer.VSYNC_DISABLED)
	Engine.max_fps=prefs.fps

const VIEWS=["hall","shelf10","trophies","round","combos"]
var inspect_index:=0
var preview_chapter:=-1
var travel:=0.

func district()->int:
	return Block.district(s.get("stage",1),s.get("goal",20)) if page!="menu" else 0

func room_plate(texture:Texture2D,shade:float=0.)->void:
	var plate:=TextureRect.new()
	plate.texture=texture
	plate.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	put(plate,0,0,1920,1080)
	plate23=plate
	plate.set_meta("page",page)
	if texture.resource_path.ends_with("/court.png"):
		var area:=district()
		plate.self_modulate=Color(Block.LIGHT[area])
		if area!=1:
			var row:=TextureRect.new()
			row.texture=Block.skyline(area)
			row.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
			put(row,0,0,1920,266)
			panel(0,261,1920,7,INK,Color.TRANSPARENT,0)
		plate.set_meta("area",area)
	Ambience23.attach(plate,prefs)
	if shade>0:panel(0,0,1920,1080,Color(INK,shade),Color.TRANSPARENT,0)

func backdrop()->void:
	plate23=null
	hall_image=null
	travel=0.
	moon_active=page=="round" and not s.get("fight",{}).is_empty() and s.bank<s.target
	var moon:=moon_table()
	toss.playfield=Toss.MOON if moon else Toss.AREA
	var place:="round" if page=="practice20" else page
	var show_hall:bool=prefs.tray3d and place in ["round","hall"]
	if not show_hall and hall:hall.pause_render()
	if page=="menu":
		if hall:hall.chapter(0)
		room_plate(preload("res://assets/block/menu.png"))
	elif page in ["shop","offer","shelf10","orders","styles","reward"] or (page=="room" and s.free in ["forge","grandforge"]):
		room_plate(preload("res://assets/block/shop.png"),.12 if page=="shop" else .45)
	elif page in ["victory","lost","record","trophies"]:
		room_plate(preload("res://assets/block/menu.png"),.37)
	elif moon or not show_hall:
		room_plate(preload("res://assets/block/court.png"),.06 if place=="round" else .48)
	if not show_hall:
		if page=="practice20":practice_backdrop()
		return
	if not hall:
		hall_view=SubViewport.new()
		hall_view.own_world_3d=true
		hall_view.size=Vector2i(1600,900)
		hall_view.msaa_3d=Viewport.MSAA_2X
		hall_view.gui_disable_input=true
		add_child(hall_view)
		hall=HallScene.instantiate()
		hall_view.add_child(hall)
	if moon:
		var team:bool=s.fight.hp.size()==2
		for i in s.fight.hp.size():
			var spot:=Hall.spot22(i,team,s.route.type=="boss")
			paint(spot.x-120,324,240,14,CREAM)
	var shot:String=VIEWS[inspect_index] if page=="hall" else place
	var ids:=["boss1"]
	if s and s.get("fight",{}):
		ids=[s.route.art] if s.route.type!="pack" else [{"medics":"medic","sappers":"fuse","necro21":"necro21"}.get(s.route.art,"thief"),"guard"]
	elif page=="round":ids=[]
	var chapter_index:=posmod(floori((s.get("stage",1)-1)/5.),4)
	if page=="hall" and preview_chapter>=0:
		chapter_index=preview_chapter
		ids=["boss"+str(chapter_index+1)]
	hall.chapter(chapter_index)
	var bright:bool=place=="round" and s.get("series",0)>=4 and duration()>0 and prefs.flash
	hall.key_light.shadow_enabled=not moon
	hall.key_light.rotation_degrees=Vector3(-79,-24,0) if moon else Vector3(-53,-29,0)
	hall.edge_light.rotation_degrees=Vector3(-12,135,0) if moon else Vector3(-23,154,0)
	hall.camera.environment.ambient_light_energy=.55 if moon else .42
	hall.key_light.light_energy=(1.4 if bright else 1.03) if moon else (.98 if bright else .78)
	hall.edge_light.light_energy=.78 if bright else .51
	if previous_page and hall.is_processing() and hall.eyes_on and hall.eyes_on!=shot and duration()>0:
		travel=duration()*(1.08 if page=="hall" else .68)
	if moon or hall.moon:travel=0.
	hall_view.transparent_bg=moon
	hall.moon=moon
	hall.camera.cull_mask=2 if moon else 3
	hall.camera.environment.background_mode=Environment.BG_CLEAR_COLOR if moon else Environment.BG_COLOR
	hall.set_cast(ids)
	hall.station(shot,travel,duration()>0,prefs.particles)
	if place=="round" and s and s.get("fight",{}):
		hall.boss22=s.route.type=="boss"
		hall.place_cast(s.fight.pick,s.fight.hp)
	hall_image=TextureRect.new()
	hall_image.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	hall_image.texture=hall_view.get_texture()
	put(hall_image,0,0,1920,1080)
	if moon:return
	if page=="practice20":practice_backdrop()

func hall_tour()->void:
	if not s:button("P   ·   "+t("drills20"),1370,57,478,76,"drills20",0,MINT)
	panel(62,42,488,161,DIM,SUN,22,6)
	var chapter_index:int=hall.chapter20
	label(t("chapter")+" "+str(chapter_index+1)+"   /   "+t("hour20"+str(chapter_index)),82,53,448,53,29,CREAM)
	for i in 4:
		var b:=button(str(i+1),83+i*113,118,100,60,"chapter20",i,SUN if i==chapter_index else TEAL,true,29)
		tip(b,t("hour20"+str(i))+"    ·    "+t("boss"+str(i+1)))
	panel(180,917,1560,118,DIM,SUN,26,8)
	var keys:=["view15","shop15","wall15","table15","left15"]
	for i in VIEWS.size():
		button(t(keys[i]),208+i*244,940,228,68,"view15",i,SUN if i==inspect_index else TEAL,true,26)
	button("Esc   "+t("back"),1452,940,260,68,"back",0,MINT,true,26)

func end_pan()->void:
	if hall and hall.animating:hall.settle()
	if pan and pan.is_valid():
		pan.custom_step(1.)
		pan.kill()
	pan=null

func pan_to_page()->void:
	if hall_image:
		if travel>0 and page!="hall":
			pan=layer.create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
			for child in layer.get_children().slice(1):
				if child!=notice and child!=tooltip:
					pan.tween_property(child,"modulate:a",child.modulate.a,travel*.48).from(0.).set_delay(travel*.52)
		return
	if duration()<=0 or previous_page==page or previous_page.is_empty():return
	var delta:=Vector2.ZERO
	if page=="shelf10" or (page=="shop" and previous_page=="reward"):delta.y=-98
	elif page=="round" and previous_page=="shelf10":delta.y=98
	elif page=="round" and previous_page in ["dice","combos"]:delta.x=-64 if previous_page=="dice" else 64
	elif previous_page=="round" and page in ["dice","combos"]:delta.x=64 if page=="dice" else -64
	if not delta:return
	var seconds:float=[.22,.10,0.,.31][prefs.speed]
	pan=layer.create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	# Keep the felt backdrop fixed while the wood and controls move at distinct speeds.
	for child in layer.get_children().slice(1):
		if child==notice or child==tooltip:continue
		var amount:=.58 if child.has_meta("scenery") else (1.12 if child==tray_image else 1.)
		var dest:Vector2=child.position
		pan.tween_property(child,"position",dest,seconds).from(dest+delta*amount)

func render() -> void:
	if stage20:stage20.release()
	end_pan()
	if is_instance_valid(layer):
		remove_child(layer)
		layer.queue_free()
	layer=Control.new()
	add_child(layer)
	layer.size=Vector2(1920,1080)
	layer.mouse_filter=Control.MOUSE_FILTER_IGNORE
	buttons.clear()
	if tray:tray.stop()
	tray_image=null
	opening_cup=null
	radio=null
	court_menu=null
	die_nodes.clear()
	ornaments.clear()
	item_nodes.clear()
	drag={}
	input=null
	backdrop()
	match page:
		"arsenal19":arsenal19()
		"report19":report19(profile.history[index] if stack and stack.back()[0]=="record" else s)
		"replace19":confirm_replace19(replay19.key,t("daily19") if replay19.mode==1 else t("mode"+str(replay19.mode))+"   /   "+t("set"+str(replay19.kit)),true)
		"replace_start":
			var run_key:=today() if mode==1 else seed_text.strip_edges()
			confirm_replace19(run_key,t("daily19") if daily_practice() else t("mode"+str(mode))+"   /   "+t("set"+str(starter)),false)
		"powers19":powers_page19()
		"drills20":drills20()
		"practice20":practice20()
		"hall":hall_tour()
		"menu": menu()
		"elements22":element_menu22()
		"new": setup_run()
		"room","push","evolve","collection","tricks":show_special()
		"map": show_map()
		"book17":guide_page()
		"round": board()
		"wager26","extend26":confirm26()
		"shop": shop_page()
		"styles":style_page()
		"orders":orders_page()
		"trophies":trophy_gallery(false)
		"shelf10":shelf_page()
		"relic": relic_page()
		"offer","consume": offer_page()
		"combos": hands_page()
		"dice","gallery18": dice_page()
		"journal": journal()
		"record": end_screen(profile.history[index])
		"lost","victory": end_screen(summary(s))
		"reward": reward_page()
		"options": settings()
		"keys": controls()
		"pause": paused()
		"debug":
			if is_instance_valid(dbg): dbg.draw_page(self)
	if s and s.debug and page!="menu": label("DEBUG",2,0,130,26,18,RED)
	tooltip=panel(0,0,531,190,INK,SUN)
	tooltip.z_index=50
	tiptext=label("",22,9,487,171,22,CREAM,0,true,true)
	tiptext.reparent(tooltip,false)
	tooltip.hide()
	if page=="reward":notice=label("",80,952,655,91,26,CREAM,1,true,true)
	elif page in ["lost","victory"]:notice=label("",868,33,713,86,26,CREAM,1,true,true)
	elif page=="round":notice=label("",590,361,738,57,25,CREAM)
	else:notice=label("",310,952,1300,91,26,CREAM)
	notice.add_theme_stylebox_override("normal",skin(INK,RED))
	notice.z_index=60
	notice.hide()
	for key in ["crt","grain","chroma"]:post.material.set_shader_parameter(key,prefs[key] and not prefs.reduced)
	post.material.set_shader_parameter("look",prefs.look)
	post.visible=prefs.look!=0 or (not prefs.reduced and (prefs.crt or prefs.grain or prefs.chroma))
	sounds.apply(prefs,not s.is_empty() and page!="menu")
	sounds.place(district())
	if previous_page!=page and buttons.size()>0:
		if Input.get_connected_joypads().size():buttons[0].grab_focus()
		for i in buttons.size():
			buttons[i].focus_next=buttons[i].get_path_to(buttons[(i+1)%buttons.size()])
			buttons[i].focus_previous=buttons[i].get_path_to(buttons[i-1])
	pan_to_page()
	if previous_page!=page and duration()>0:
		entry23()
	previous_page=page
	if celebration and not busy:
		toast("    •    ".join(celebration))
		celebration.clear()

func toast(txt:String) -> void:
	toast_serial+=1
	var id:=toast_serial
	notice.text=txt
	notice.show()
	await get_tree().create_timer(2.2).timeout
	if is_inside_tree() and toast_serial==id and is_instance_valid(notice):notice.hide()

func go_lens()->void:
	stack.append([page,tab,offset,index])
	page="dice"
	render()

func go(dest:String) -> void:
	if dest=="dice":inspect_die(0)
	if dest=="pause" and not pause_at:
		persist()
		pause_at=Time.get_ticks_msec()
	stack.append([page,tab,offset,index])
	page=dest
	if dest=="trophies":
		var data:Dictionary=profile.history[index] if stack.back()[0]=="record" else s
		trophy_stage=clampi(int((data.stage-1)/5.),0,2)
	offset=0
	tab=0
	render()

func back() -> void:
	if page=="practice20":
		r=null
		s={}
		page="drills20"
		render()
	elif rebind:
		rebind=""
		render()
	elif tutorial>=0 and not stack:
		tutorial=-1
		to_menu()
	elif stack:
		if page=="pause":
			pause_at=0
			last_time=Time.get_ticks_msec()
		var old:Array=stack.pop_back()
		if page=="gallery18" and old[0]=="dice" and lens_return:
			lens_die=lens_return[0]
			lens_face=lens_return[1]
			lens_zoom=lens_return[2]
			lens_return=[]
		if page=="dice":lens_copy={}
		rotate_from=null
		page=old[0]
		tab=old[1]
		offset=old[2]
		index=old[3]
		render()
	elif page in ["lost","victory"]: to_menu()
	elif page!="menu":go("pause")

func merge_profile(loaded:Dictionary)->void:
	profile.merge(loaded,true)
	if not profile.has("ascent_unlocked"):
		profile.ascent_unlocked=2 if profile.unlocked>=4 else 1

func to_menu() -> void:
	pause_at=0
	s={}
	r=null
	page="menu"
	stack.clear()
	render()

func record_progress() -> void:
	if s.debug or tutorial>=0: return
	if s.phase=="victory" and s.mode==0 and s.diff!=D.TEST_DIFFICULTY:
		var ascent:=D.ascent(s.diff)
		if ascent:
			profile.ascent_unlocked=maxi(profile.ascent_unlocked,mini(D.ASCENT_LEVELS,ascent+1))
		elif s.diff==3:
			profile.ascent_unlocked=maxi(profile.ascent_unlocked,2)
		profile.unlocked=maxi(profile.unlocked,mini(4,D.difficulty_index(s.diff)+1))
	if s.phase in ["victory","lost"]:
		var rec:=summary(s).duplicate(true)
		if s.get("recorded",false) and profile.history.size():
			profile.history[0]=rec
		else:
			profile.history.push_front(rec)
			if profile.history.size()>100:profile.history.pop_back()
			profile.runs+=1
			if rec.won:profile.wins+=1
			s.recorded=true
		profile.best=maxf(profile.best,s.stats.best)
	for pair in [["r",s.owned+s.stats.trophies],["m",s.stats.mods],["c",s.stats.cleared],["f",s.stats.etch],["y",s.synergies]]:
		for id in pair[1]:
			var key:String=pair[0]+str(id)
			if not key in profile.found: profile.found.append(key)
	save_profile()

func save_profile() -> void:
	profile.prefs=prefs
	if not Save.save("profile.dat",profile): toast(t("error"))

func persist() -> void:
	if not s or tutorial>=0 or s.debug or page=="practice20":return
	var now:=Time.get_ticks_msec()
	if last_time and not pause_at:s.elapsed+=(now-last_time)/1000.0
	last_time=now
	var save_ach:=false
	for a in Run.G.unlock(s):
		if a not in profile.ach:
			profile.ach.append(a)
			save_ach=true
			celebration.append(t("newset")+"   "+t("set"+str(a+1)) if a<9 else "✓   "+t("ach"+str(a)))
	if save_ach or s.phase in ["lost","victory","reward","shop","room"]:record_progress()
	restored={} if s.phase=="lost" else s
	if not Save.save("run.dat",restored if restored else {"version":int(D.balance.version),"finished":true}):toast(t("error"))

func launch(game:Run) -> void:
	detour_lane19=-1
	op19=0
	offer19=0
	di=0
	fi=0
	sacrifice=0
	second=0
	r=game
	s=r.s
	view_stage=0
	last_time=Time.get_ticks_msec()
	stack.clear()
	page=s.phase
	if smith19():default_forge19()
	alt_stage=-1
	hidden_stage=-1
	offset=0
	persist()
	render()

func entry23()->void:
	if previous_page=="map" and page=="round" and s.route.type=="boss":
		Passage23.play(self,"boss")
		sounds.cue24("boss")
	elif previous_page=="round" and page in ["reward","victory","lost"] and not skip_animation:
		if page=="lost":
			Passage23.play(self,"defeat")
			sounds.cue24("break")
		else:
			Ambience23.react(plate23,"open")
			Passage23.play(self,"reward")
			if page=="victory":sounds.collect()
	elif page=="shop" and previous_page in ["reward","map","room"] and s.free in ["rare","treasury","vault"]:
		Ambience23.react(plate23,"open")
		sounds.cue24("chest")

func purchased23(icon:String="",origin:=Vector2(396,317),price:int=-1)->void:
	if price==0:sounds.collect()
	else:sounds.play("buy")
	changed()
	talk.purchase(self,maxi(price,0))
	if page!="shop" or duration()<=0:return
	Ambience23.react(plate23,"buy")
	if icon:Passage23.play(self,"buy",{"icon":icon,"start":origin})

func changed() -> void:
	view_stage=0
	if s.phase=="room" and not s.event.done:
		sacrifice=0
		second=0
	var before:int=s.synergies.size()
	Run.K.discover(s)
	if s.synergies.size()>before:celebration.append(t("synergy")+"   "+item("y"+str(s.synergies.back())))
	page=s.phase
	if smith19():default_forge19()
	stack.clear()
	offset=0
	persist()
	render()
	if s.synergies.size()>before:celebrate_link("y"+str(s.synergies.back()),duration())

func setting(key:String,direction:int=1) -> void:
	if key=="keys":
		go("keys")
		return
	match key:
		"master","music","sound":prefs[key]=clampi(prefs[key]+direction*5,0,100)
		"materials":prefs.materials=(prefs.materials+1)%3
		"look":prefs.look=(prefs.look+1)%(profile.unlocked+1)
		"scale":prefs.scale=snappedf(clampf(prefs.scale+direction*0.05,0.85,1.15),0.05)
		"speed","mode","size","lang":prefs[key]=(prefs[key]+1)%int({"speed":4,"mode":3,"size":4,"lang":2}[key])
		"fps":prefs.fps={60:90,90:120,120:144,144:240,240:60}[prefs.fps]
		_:prefs[key]=not prefs[key]
	if key in ["mode","size","vsync","fps"]:display()
	render()
	save_profile()

func dispatch(key:String,arg:Variant=0) -> void:
	if busy:return
	if key=="court_menu":
		if not court_menu:return
		court_menu.visible=not court_menu.visible
		if court_menu.visible:court_menu.get_node("combos").grab_focus()
		hide_tip()
		return
	if court_menu:court_menu.hide()
	if page=="practice20":
		match key:
			"back":back();return
			"bank":resolve("bank");return
			"lesson20":open_lesson20(arg)
			"tactic":
				if not r.tactic(arg[0],arg[1]):return
			"clue20":clue20=not clue20
			"craft20":
				if not r.power(1,arg):return
				sounds.marker()
			_:return
		render()
		return
	match key:
		"drills20":
			if page in ["menu","hall"] and not s:go("drills20")
		"lesson20":
			if page=="drills20":
				open_lesson20(arg)
				render()
		"chapter20":
			if page=="hall" and arg in range(4):
				preview_chapter=arg
				inspect_index=0
				render()
		"hall":
			preview_chapter=-1
			inspect_index=0
			go("hall")
		"view15":
			inspect_index=arg
			render()
		"back":back()
		"exit":get_tree().quit()
		"elements22":
			if page=="new" and mode!=1:go("elements22")
		"element22":
			if page=="elements22":
				change22(arg)
				render()
		"new":
			loadout22=[]
			mode=0
			starter=0
			diff=D.FIRST_ASCENT
			seed_text=""
			go("new")
		"again":
			to_menu()
			dispatch("new")
		"continue":
			if restored:launch(Run.new("",0,restored))
		"start","confirm_start":
			if page!=("new" if key=="start" else "replace_start"):return
			if not difficulty_available(diff):return
			var run_key:=today() if mode==1 else seed_text.strip_edges()
			if mode==1 and not daily_practice() and run_key in profile.days:return
			if key=="start" and restored:
				go("replace_start")
				return
			if key=="confirm_start" and mode==1 and arg!=run_key:
				back()
				return
			if mode==1 and diff!=D.TEST_DIFFICULTY:
				profile.days.append(run_key)
				save_profile()
			# As with a daily replay, practice uses the day’s key in classic mode.
			var fresh:=Run.new(run_key,diff,{},starter,0 if daily_practice() else mode)
			if mode!=1:Elements.equip(fresh.s,loadout22)
			launch(fresh)
		"mode":
			mode=arg
			if mode==1:
				diff=0
				starter=0
			elif diff==0:
				diff=D.FIRST_ASCENT
			render()
		"starter":
			starter=arg
			render()
		"collection","tricks":go(key)
		"select_node":
			view_stage=arg[0]+1
			view_lane=arg[1]
			render()
		"atlas_home":
			view_stage=0
			render()
		"shelf10":
			if page=="round" and tutorial<0:go(key)
		"tactic":
			if r.tactic(arg[0],arg[1]):persist();render()
		"links":
			go("collection")
			tab=2
			render()
		"mission":
			if Run.C.choose(s,s.contract<0):
				persist()
				render()
		"push":
			if r.push(arg):changed()
		"evolve":
			evo_id=arg
			go("evolve")
		"branch":
			if r.evolve(evo_id,arg):
				sounds.play("relic")
				persist()
				back()
		"trick":
			if r.trick(arg[0],arg[1]):
				sounds.play("relic")
				persist()
				back()
			else:toast(t("failed"))
		"sac":
			if sacrifice==arg:
				sacrifice=second
				second=0
			elif second==arg:second=0
			elif not sacrifice or s.free in ["pawn","casino19"]:sacrifice=arg
			else:second=arg
			render()
		"arsenal19":
			if page in ["round","map","shop"] and s and tutorial<0:go(key)
		"report19":
			if page in ["arsenal19","record","lost","victory"]:go(key)
		"retry19":
			if page in ["record","lost","victory"]:
				replay19=profile.history[index] if page=="record" else summary(s)
				if restored:
					go("replace19")
					return
			elif page!="replace19" or not arg:return
			if not replay19:return
			var rec:=replay19
			replay19={}
			pause_at=0
			var retry:=Run.new(rec.key,rec.diff,{},rec.kit,0 if rec.mode==1 else rec.mode)
			Elements.equip(retry.s,rec.get("elements22",[]))
			launch(retry)
		"detour19":
			if page=="map":toggle_detour19()
		"visit19":
			if page=="room" and Run.Rooms.visit19(s):
				sounds.play("buy")
				changed()
		"wave19":
			if page=="room" and Run.Rooms.wave19(r):changed()
		"powers19":
			if page!="round" or tutorial>=0 or not r.choosing():return
			var groups:=Run.Actions19.available(s)
			if not groups:return
			choose_power19(groups[0])
			go("powers19")
		"family19":
			if page=="powers19" and arg in Run.Actions19.available(s):
				choose_power19(arg)
				render()
		"target19":
			if page=="powers19" and r.power_preview(focus19,arg):
				target19=arg
				render()
		"cast19":
			if page=="powers19" and r.power(focus19,target19):
				sounds.play("relic")
				changed()
		"smith19":
			if smith19() and arg in range(4):
				op19=arg
				offer19=0
				render()
		"option19":
			if smith19():
				offer19=arg
				render()
		"action":
			if page!="room":return
			var forging:=smith19()
			var acted:=Forge.apply(s,op19,di,fi,offer19) if forging else Run.Rooms.act(s,sacrifice,second,di,arg)
			if acted:
				changed()
				if forging:
					Ambience23.react(plate23,"smith")
					Passage23.play(self,"smith")
					sounds.cue24("hammer")
				else:sounds.play("buy")
			else:toast(t("failed"))
		"random":
			seed_text=Crypto.new().generate_random_bytes(5).hex_encode().to_upper()
			render()
		"diff":
			if not difficulty_available(arg):return
			diff=arg
			render()
		"journal","stats":
			go("journal")
			tab=0 if key=="journal" else 6
			render()
		"record":
			stack.append([page,tab,offset,index])
			page="record"
			index=arg
			render()
		"options","pause","combos","dice","map":
			if page==key:back()
			else:go(key)
		"inspect":
			inspect_die(arg)
			go_lens()
		"preview18":
			if page not in ["offer","consume","room"]:return
			var offer:Dictionary={"kind":"forge"} if page=="room" else current_offer()
			var copy:=Forge.compare(s,op19,di,fi,offer19) if smith19() else Preview.change(s,offer,di,fi,value,choice)
			if not copy:return
			inspect_die(di,copy)
			if offer.kind in ["value","multi"]:
				for step in s.dice.size():
					var slot:int=(di+step)%s.dice.size()
					var side:=Preview.sides(copy,slot).find(value)
					if side>=0:
						lens_die=slot
						lens_face=side
						break
			go_lens()
		"gallery18":
			if page=="dice":lens_return=[lens_die,lens_face,lens.zoom]
			lens_die=clampi(arg,0,24)
			lens_mark=0
			lens_face=4
			lens_zoom=1.
			rotate_from=null
			go("gallery18")
		"lens_face":
			choose_face18(arg)
			render()
		"lens_die":
			switch_die(arg)
			render()
		"sample_mark":
			lens_mark=(lens_mark+1)%12
			render()
		"zoom18":lens.adjust(lens.zoom+arg)
		"after18":
			lens_after=arg
			lens_zoom=lens.zoom
			render()
		"copy":
			DisplayServer.clipboard_set(s.key)
			toast(s.key)
		"saves":
			persist()
			to_menu()
		"finish":
			if s.phase=="victory" and not s.debug:
				restored={}
				Save.save("run.dat",{"version":int(D.balance.version),"finished":true})
			to_menu()
		"setting","decrease":setting(arg,-1 if key=="decrease" else 1)
		"bind":
			rebind=arg
			render()
		"offset","tab","di","fi","hand","choice","value":
			if key=="tab":offset=0
			set(key,arg)
			render()
		"book17":
			if page=="round" and tutorial<0 and s.route.type=="boss":guide_id=s.route.art
			elif page=="map" and s.map[view_stage-1][view_lane].type=="boss":guide_id=gate_node().art
			else:return
			go("book17")
		"gate17":
			if page!="map" or s.phase!="map":return
			var choices:Array=s.seals.get(view_stage,[])
			if not choices:return
			var current:int=choices.find(hidden_id) if hidden_stage==view_stage else -1
			var next:int=choices.find(arg) if arg is String else current+1
			if next==current or next not in range(choices.size()):hidden_stage=-1
			else:
				hidden_stage=view_stage
				hidden_id=choices[next]
				alt_stage=-1
			render()
		"rival14":
			if page=="map" and s.phase=="map" and s.map[view_stage-1][view_lane].type=="boss":
				hidden_stage=-1
				alt_stage=-1 if alt_stage==view_stage else view_stage
				render()
		"node":
			if r.start(arg,alt_stage==s.stage,hidden_id if hidden_stage==s.stage else ""):
				apply_detour19()
				hidden_stage=-1
				alt_stage=-1
				changed()
			elif s.contract==3:toast(t("challengeconflict"))
		"wager26","extend26":
			if page!="round" or tutorial>=0 or not r.choosing():return
			if key=="wager26" and r.can_all_in():go(key)
			if key=="extend26" and Run.Heat.can_extend(s):go(key)
		"cool26":
			if page=="round" and tutorial<0 and r.cool26():
				persist()
				render()
		"accept26":
			if page not in ["wager26","extend26"]:return
			var wager:=page=="wager26"
			back()
			if wager:resolve("wager26")
			elif r.extend26():
				persist()
				render()
		"roll","bank","hot":resolve(key)
		"toggle":toggle_die(arg)
		"advance":
			if r.advance():
				if page=="reward" and (s.phase!="shop" or s.free not in ["rare","treasury","vault"]):sounds.collect()
				op19=0
				offer19=0
				fi=0
				sacrifice=0
				second=0
				di=0
				changed()
		"refresh":
			if M.refresh(s):
				sounds.play("buy")
				changed()
		"relic":
			selected="r"+str(arg)
			go("relic")
		"move","swap":
			if M.move(s,int(selected.substr(1)),arg if key=="move" else false,arg if key=="swap" else 0):
				var count:int=s.synergies.size()
				Run.K.discover(s)
				if s.synergies.size()>count:celebration.append(t("synergy")+"   "+item("y"+str(s.synergies.back())))
				persist()
				back()
			else:toast(t("failed"))
		"trophies":
			if page=="trophies":back()
			elif page=="record" and profile.history[index].stats.has("trophies"):
				go("trophies")
			elif page in ["map","round","reward","shop","lost","victory"] and tutorial<0:
				go("trophies")
		"trophy_chapter":
			if page=="trophies":
				trophy_stage=arg
				render()
		"take_trophy":
			if page=="reward" and r.take_trophy(arg):
				sounds.collect()
				changed()
		"orders":
			if page=="shop" and M.order_board(s):
				order_pick=-1
				go("orders")
		"order_pick":
			if page=="orders" and arg>=0 and arg<M.order_board(s).size():
				order_pick=arg
				render()
		"order_buy":
			if page=="orders" and M.order(s,order_pick,arg):
				purchased23("r"+str(arg),Vector2(960,510))
		"style_open":
			if page=="shop" and M.paths_open(s):
				path_pick=-1
				go("styles")
		"style_select":
			if page=="styles" and arg>=0 and arg<3:
				path_pick=arg
				render()
		"style_buy":
			if page!="styles" or path_pick<0 or path_pick>=3:return
			var rid:int=M.START_PATHS[path_pick]
			if M.path_price(s,rid)>s.chips:toast(t("priceShort10"))
			elif M.buy_path(s,rid):
				purchased23("r"+str(rid),Vector2(960,510))
			else:toast(t("inventoryFull"))
		"claim":
			if page!="shop" or arg<0 or arg>=s.goods.size():return
			var offer:Dictionary=s.goods[arg]
			if offer.sold:return
			if offer.kind!="r" or offer.price or s.free=="black":
				dispatch("offer",arg)
				if s.chips<offer.price:talk.broke(self)
				return
			if not M.buy(s,arg):
				toast(t("inventoryFull"))
				return
			var origin:=Vector2(960,470)
			for child in layer.get_children():
				if child.get_meta("slot",-1)==arg:
					origin.x=child.get_rect().get_center().x
					break
			purchased23("r"+str(offer.id),origin,0)
		"offer","use":
			index=arg
			di=0
			fi=0
			choice=0
			value=1
			hand=2
			if key=="offer" and s.goods[index].kind=="bag":
				for j in s.goods[index].choices.size():
					if s.goods[index].choices[j] not in s.owned:
						choice=j
						break
			go("offer" if key=="offer" else "consume")
			if page=="offer" and s.goods[index].kind in ["kit","bag"]:
				animate_bag(s.goods[index].kind)
		"confirm","sell","credit":
			var price:int=s.goods[index].price if page=="offer" and key!="credit" else -1
			var ok:=M.buy(s,index,di,fi,value,hand,choice,key=="credit") if page=="offer" else r.use_item(index,di,fi,value,hand,key=="sell")
			if ok:
				if page=="offer":
					var g:Dictionary=s.goods[index]
					match g.kind:
						"r":purchased23("r"+str(g.id),Vector2(396,317),price)
						"bag":purchased23("r"+str(g.choices[choice]),Vector2(407+555*choice,253),price)
						"use":purchased23("u"+str(g.id),Vector2(396,317),price)
						_:purchased23("",Vector2.ZERO,price)
				else:
					sounds.play("buy")
					changed()
				if Run.G.evo(s,hand)>0 and key!="sell":dispatch("evolve",hand)
			else:toast(t("failed"))
		"learn":
			tutorial=0
			var game:=Run.new("TUTORIAL")
			game.start(0)
			game.s.target=10000.0
			game.s.fight.hp=[game.s.target]
			game.s.fight.maxhp=[game.s.target]
			launch(game)
		"tut":
			if tutorial<5:return
			if tutorial==7:back()
			else:
				tutorial+=1
				if tutorial==7:
					M.upgrade(s,"face",0,0,1,1,0,0)
					sounds.play("buy")
				render()
		"debug_cmd":
			if OS.has_feature("debug") and dbg:dbg.execute(self,arg)

func duration() -> float:
	return 0.0 if prefs.reduced else [0.42,0.19,0.0,0.42][prefs.speed]

func toggle_die(i:int) -> void:
	if tutorial>=0 and (tutorial not in [1,2] or i>1):return
	if r.choosing() and r.iced(i):
		toast(t("frost17"))
		return
	if not r.toggle(i):return
	sounds.marker()
	if tutorial>=0:tutorial=2 if s.held==3 else 1
	render()
	persist()
	var n:TextureRect=die_nodes[i]
	if tray_image:tray.lift_die(i,duration()*.43)
	elif duration()>0:
		n.create_tween().tween_property(n,"scale",n.scale,duration()*.43).from(n.scale*1.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func animate_bag(kind:String) -> void:
	if duration()==0:return
	var node:=pic(kind,786,291,348,348)
	node.z_index=15
	var tw:=node.create_tween()
	tw.tween_property(node,"rotation",0.24,duration()*0.38).from(-0.2)
	tw.tween_property(node,"scale",Vector2(1.45,1.45),duration()*0.54)
	tw.parallel().tween_property(node,"modulate:a",0.0,duration()*0.54)
	tw.tween_callback(node.queue_free)

func resolve(action:String) -> void:
	var practice:=page=="practice20" and action=="bank"
	var wager:=action=="wager26"
	if (page!="round" and not practice) or (not wager and Time.get_ticks_msec()-last_action<125):return
	var forced: Array=[]
	if tutorial>=0:
		if action!={0:"roll",2:"roll",3:"hot",4:"bank"}.get(tutorial,""):return
		forced={0:[5,5,1,2,3],2:[0,0,2,2,2],3:[0,1,2,3,4]}.get(tutorial,[])
	var banking:=action=="bank"
	var first_throw:bool=action=="roll" and s.side.rolls==0 and opening_cup!=null
	var held:int=r.frozen_mask() if action=="hot" else s.held
	var old_bank:float=s.bank
	var power:float=r.total() if banking else 0.
	var live:bool=s.bank<s.target and not s.fight.is_empty()
	var was_duel:bool=banking and live
	var foe_before:Dictionary=s.fight.duplicate() if live else {}
	var foe_art:String=s.route.art if live else ""
	var before_hot:Dictionary=r.preview if action=="hot" else {}
	# Keep the selected hand intact so the player can compare different tactics.
	var original:Run=r if practice else null
	if practice:
		r=Run.new("",0,s.duplicate(true))
		s=r.s
	var note:Dictionary=talk.before(self,action) if not practice and tutorial<0 else {}
	var ok:=r.all_in() if wager else (r.bank() if banking else r.roll(action=="hot",forced))
	if not ok:
		if practice:
			r=original
			s=r.s
		return
	skip_reveal()
	last_action=Time.get_ticks_msec()
	busy=true
	skip_animation=false
	shelf_pending=false
	hide_tip()
	if not practice:persist()
	if tutorial>=0:tutorial+=1
	var speed:=duration()
	if not banking:
		if first_throw:
			speed*=.80/.42
		else:
			speed*=1.23 if prefs.speed==0 else 1.
			if r.preview.get("id",-1)>=7:speed*=1.10
		var vals:Array=r.last.get("preview",r.preview).get("resolved",r.last.get("values",s.values))
		if before_hot and speed>0 and prefs.particles and prefs.flash:
			var burst:=ComboFX.new()
			layer.add_child(burst)
			burst.start(before_hot,toss.centers,s.dice,true,speed*.73)
		var releases:Array[Vector3]=[]
		if first_throw:releases=cup_releases(vals.size())
		toss.throw_dice(s.stats.rolls,vals.size(),held,s.dice,releases)
		sounds.roll(toss.contacts,speed)
		if radio and speed>0:radio.beat(.7)
		if first_throw:pour_dice(vals,speed)
		else:roll_from_table(vals,held,speed)
		if wager and r.last.event=="bank":
			# One committed action, with the roll shown before its automatic strike.
			if speed>0:
				animation_timer=get_tree().create_timer(speed+.04)
				await animation_timer.timeout
				if not is_inside_tree():return
			banking=true
			was_duel=live
			power=r.last.power26
			speed=0. if skip_animation else duration()
	if banking:
		var amount:float=r.last.attack.net
		if radio and speed>0:radio.beat(1.)
		if was_duel and speed==0.:sounds.impact(false,r.last.attack.barrier>0. and not r.last.attack.pierce)
		if speed>0:
			var heavy:bool=r.last.preview.id>=7 or amount>=P.mul(s.target,.5)
			if heavy:speed*=1.32
			if r.last.preview.id==8 and prefs.speed==0:speed*=1.07
			if was_duel:
				if prefs.speed==3:speed=1.30 if heavy else 1.06
				elif prefs.speed==0 and (r.last.attack.effect or foe_before.hp.size()==2):speed=maxf(speed,.54)
				speed=Clash.Finish.duration(speed,prefs.speed,foe_art,foe_before,r.last.attack,prefs.particles)
			var tally:=Tally24.new()
			tally.start(self,power,was_duel,heavy,speed)
			if prefs.particles:
				var links:=ComboFX.new()
				layer.add_child(links)
				links.start(r.last.preview,toss.centers,s.dice,false,tally.lead+speed*.85)
			bank_fx(r.last.preview,speed,tally,old_bank)
			if was_duel:impact8(foe_before,foe_art,r.last.preview,speed,heavy,tally)
			speed+=tally.lead
	if speed>0:
		animation_timer=get_tree().create_timer(speed+0.02)
		await animation_timer.timeout
		if not is_inside_tree():return
		if not skip_animation and r.last.get("event")=="bust":
			if tray_image:tray_image.hide()
			var reply_time:=speed*.45
			var answer:Dictionary=r.last.get("attack",{})
			if live and answer and (answer.block or answer.tax or answer.effect):
				if prefs.speed==3:reply_time=.59
				impact8(foe_before,foe_art,{},reply_time,false)
			shatter(reply_time*.97)
			animation_timer=get_tree().create_timer(reply_time)
			await animation_timer.timeout
			if not is_inside_tree():return
	animation_timer=null
	if skip_animation:speed=0.
	busy=false
	if practice:
		last20=r.last.attack
		r=original
		s=r.s
		if Drills.solved(s.route.art,last20):completed20[lesson20]=true
		shelf_pending=false
		render()
		return
	page=s.phase
	if shelf_pending and page=="round" and tutorial<0:
		go("shelf10")
		return
	render()
	if not banking:land(speed)
	if note:talk.after(self,note)
	if prefs.shake and speed>0 and r.last.get("event")=="bust":
		var tw:=layer.create_tween()
		tw.tween_property(layer,"position:x",0.0,0.17).from(9.0).set_trans(Tween.TRANS_ELASTIC)

func _input(event:InputEvent) -> void:
	if busy:
		# The result has already been saved. A second press cannot repeat it.
		if event is InputEventKey and event.pressed and not event.echo:
			if event.keycode==KEY_TAB and animation_timer:
				if r.last.get("event","")!="bank":sounds.skip_throw()
				else:sounds.skip_score24()
				skip_animation=true
				animation_timer.time_left=0.
			elif event.keycode==KEY_UP and KEY_UP not in prefs.keys.values() and tutorial<0:
				shelf_pending=true
			elif event.keycode==KEY_ESCAPE:shelf_pending=false
		if event is InputEventKey or event is InputEventMouseButton:get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and event.echo and event.keycode in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]:
		get_viewport().set_input_as_handled()
		return
	if (event is InputEventKey or event is InputEventMouseButton) and event.pressed:end_pan()
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_TAB and page=="round" and skip_reveal():
			get_viewport().set_input_as_handled()
			return
		if event.keycode==KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			if court_menu and court_menu.visible:
				court_menu.hide()
				return
			back()
			return
		if court_menu and court_menu.visible:
			var focus:=get_viewport().gui_get_focus_owner()
			var links:=court_menu.get_children().filter(func(n):return n.has_meta("court_link"))
			if event.keycode in [KEY_UP,KEY_DOWN,KEY_TAB]:
				var direction:=-1 if event.keycode==KEY_UP or event.shift_pressed else 1
				links[posmod(links.find(focus)+direction,links.size())].grab_focus()
			elif event.keycode in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE] and focus in links:
				dispatch(focus.get_meta("court_link"))
			get_viewport().set_input_as_handled()
			return
		if page in ["wager26","extend26"]:
			if event.keycode in [KEY_ENTER,KEY_KP_ENTER] and not get_viewport().gui_get_focus_owner():
				get_viewport().set_input_as_handled()
				dispatch("accept26")
			return
		if page=="elements22":
			if event.keycode in [KEY_ENTER,KEY_KP_ENTER]:back()
			elif event.keycode>=KEY_1 and event.keycode<=KEY_6:dispatch("element22",Elements.NAMES[event.keycode-KEY_1])
			else:return
			get_viewport().set_input_as_handled()
			return
		if page in ["practice20","drills20"]:
			if practice_key20(event.keycode):get_viewport().set_input_as_handled()
			return
		if page in ["menu","hall"] and not s and event.keycode==KEY_P:
			get_viewport().set_input_as_handled()
			dispatch("drills20")
			return
		if page in ["dice","gallery18"]:
			var code18:int=event.keycode
			if code18 in [KEY_LEFT,KEY_RIGHT]:dispatch("lens_die",lens_die+(1 if code18==KEY_RIGHT else -1))
			elif code18 in [KEY_EQUAL,KEY_PLUS,KEY_MINUS,KEY_KP_ADD,KEY_KP_SUBTRACT]:dispatch("zoom18",-.1 if code18 in [KEY_MINUS,KEY_KP_SUBTRACT] else .1)
			elif code18>=KEY_1 and code18<=KEY_6:dispatch("lens_face",code18-KEY_1)
			elif code18==KEY_SPACE and page=="gallery18":dispatch("sample_mark")
			elif code18==KEY_SPACE and lens_copy:dispatch("after18",not lens_after)
			elif code18==prefs.keys.dice:back()
			else:
				if code18==KEY_DOWN and stack and stack.back()[0]=="round":back()
				else:return
			get_viewport().set_input_as_handled()
			return
		if rebind:
			for k in prefs.keys:
				if prefs.keys[k]==event.keycode:prefs.keys[k]=prefs.keys[rebind]
			prefs.keys[rebind]=event.keycode
			rebind=""
			save_profile()
			render()
			get_viewport().set_input_as_handled()
			return
		if page=="hall" and event.keycode>=KEY_1 and event.keycode<=KEY_4:
			get_viewport().set_input_as_handled()
			dispatch("chapter20",event.keycode-KEY_1)
			return
		if page=="hall" and event.keycode in [KEY_L,KEY_LEFT,KEY_RIGHT,KEY_DOWN,KEY_UP]:
			get_viewport().set_input_as_handled()
			if event.keycode==KEY_L:back()
			else:dispatch("view15",posmod(inspect_index+(1 if event.keycode in [KEY_RIGHT,KEY_UP] else -1),VIEWS.size()))
			return
		if event.keycode==KEY_L and ((page=="menu" and prefs.tray3d) or (page=="round" and hall_image and KEY_L not in prefs.keys.values())):
			get_viewport().set_input_as_handled()
			dispatch("hall")
			return
		if event.keycode==KEY_F3 and OS.has_feature("debug") and s and tutorial<0:
			if not dbg:
				dbg=load("res://tools/debug.gd").new()
				add_child(dbg)
			if page=="debug":back()
			else:go("debug")
			return
		if page in ["shelf10","dice","combos"] and stack and stack.back()[0]=="round" and event.keycode==KEY_DOWN:
			get_viewport().set_input_as_handled()
			back()
			return
		if page=="map" and event.keycode==KEY_S and s.phase=="map":
			get_viewport().set_input_as_handled()
			dispatch("gate17")
			return
		if event.keycode==KEY_D and (page in ["map","book17"] or (page=="round" and KEY_D not in prefs.keys.values())):
			get_viewport().set_input_as_handled()
			if page=="book17":back()
			else:dispatch("book17")
			return
		if page=="map" and event.keycode==KEY_R and s.phase=="map":
			get_viewport().set_input_as_handled()
			dispatch("rival14")
			return
		if event.keycode==KEY_K and tutorial<0 and page in ["round","map","shop","arsenal19"] and (page!="round" or KEY_K not in prefs.keys.values()):
			get_viewport().set_input_as_handled()
			if page=="arsenal19":back()
			else:dispatch("arsenal19")
			return
		if smith19() and op19 in [2,3] and event.keycode in [KEY_Q,KEY_E]:
			get_viewport().set_input_as_handled()
			dispatch("fi",posmod(fi+(1 if event.keycode==KEY_E else -1),6))
			return
		if smith19() and (event.keycode in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_SPACE,KEY_ENTER,KEY_KP_ENTER] or (event.keycode>=KEY_1 and event.keycode<=KEY_5)):
			get_viewport().set_input_as_handled()
			if event.keycode==KEY_SPACE:dispatch("preview18")
			elif event.keycode in [KEY_ENTER,KEY_KP_ENTER]:dispatch("action",0)
			elif event.keycode in [KEY_LEFT,KEY_RIGHT]:dispatch("option19",posmod(offer19+(1 if event.keycode==KEY_RIGHT else -1),Forge.options(s,op19).size()))
			elif event.keycode in [KEY_UP,KEY_DOWN]:dispatch("smith19",posmod(op19+(1 if event.keycode==KEY_DOWN else -1),4))
			else:dispatch("di",event.keycode-KEY_1)
			return
		if page=="map" and event.keycode==KEY_B and s.phase=="map":
			get_viewport().set_input_as_handled()
			dispatch("detour19")
			return
		if page=="room" and room_key19(event.keycode):
			get_viewport().set_input_as_handled()
			return
		if page=="powers19":
			get_viewport().set_input_as_handled()
			var groups:=Run.Actions19.available(s)
			if event.keycode in [KEY_LEFT,KEY_RIGHT] and groups:
				var pos:=groups.find(focus19)+(1 if event.keycode==KEY_RIGHT else -1)
				dispatch("family19",groups[posmod(pos,groups.size())])
			elif event.keycode>=KEY_1 and event.keycode<=KEY_5:dispatch("target19",event.keycode-KEY_1)
			elif event.keycode in [KEY_ENTER,KEY_KP_ENTER]:dispatch("cast19")
			elif event.keycode==KEY_A:back()
			return
		if page=="round" and event.keycode==KEY_A and KEY_A not in prefs.keys.values() and tutorial<0:
			get_viewport().set_input_as_handled()
			dispatch("powers19")
			return
		if page=="room" and Run.E.special(s.free) and event.keycode in [KEY_1,KEY_2,KEY_ENTER,KEY_KP_ENTER]:
			if event.keycode in [KEY_1,KEY_2]:
				get_viewport().set_input_as_handled()
				var pick:int=event.keycode-KEY_1
				if Run.E.allowed(s,pick):dispatch("action",pick)
			elif not get_viewport().gui_get_focus_owner():
				get_viewport().set_input_as_handled()
				dispatch("advance")
			return
		if page=="collection" and tab==2 and event.keycode in [KEY_LEFT,KEY_RIGHT]:
			get_viewport().set_input_as_handled()
			dispatch("offset",clampi(offset+(-5 if event.keycode==KEY_LEFT else 5),0,5*int((Run.K.SETS.size()-1)/5.)))
			return
		if event.keycode==KEY_T and page in ["trophies","map","round","shop","reward","lost","victory","record"] and tutorial<0 and (page!="round" or KEY_T not in prefs.keys.values()):
			get_viewport().set_input_as_handled()
			dispatch("trophies")
			return
		if page=="trophies" and event.keycode in [KEY_LEFT,KEY_RIGHT,KEY_1,KEY_2,KEY_3,KEY_DOWN]:
			get_viewport().set_input_as_handled()
			if event.keycode==KEY_DOWN:back()
			elif event.keycode in [KEY_LEFT,KEY_RIGHT]:dispatch("trophy_chapter",posmod(trophy_stage+(1 if event.keycode==KEY_RIGHT else -1),3))
			else:dispatch("trophy_chapter",event.keycode-KEY_1)
			return
		if page=="reward" and Run.T.choices(s) and event.keycode in [KEY_1,KEY_2,KEY_3,KEY_ENTER,KEY_KP_ENTER,KEY_UP]:
			if event.keycode in [KEY_1,KEY_2,KEY_3]:
				get_viewport().set_input_as_handled()
				dispatch("take_trophy",event.keycode-KEY_1)
			elif not get_viewport().gui_get_focus_owner():get_viewport().set_input_as_handled()
			return
		if page=="shop" and event.keycode==KEY_J:
			get_viewport().set_input_as_handled()
			dispatch("orders")
			return
		if page=="orders" and event.keycode in [KEY_LEFT,KEY_RIGHT,KEY_ENTER,KEY_KP_ENTER,KEY_1,KEY_2,KEY_3,KEY_4,KEY_5]:
			get_viewport().set_input_as_handled()
			var offers:=M.order_board(s)
			if not offers:return
			if event.keycode in [KEY_ENTER,KEY_KP_ENTER]:
				if order_pick>=0 and order_pick<offers.size():dispatch("order_buy",offers[order_pick].id)
			elif event.keycode==KEY_RIGHT:dispatch("order_pick",(order_pick+1)%offers.size())
			elif event.keycode==KEY_LEFT:dispatch("order_pick",offers.size()-1 if order_pick<0 else posmod(order_pick-1,offers.size()))
			else:dispatch("order_pick",event.keycode-KEY_1)
			return
		if page=="shop" and event.keycode==KEY_B:
			get_viewport().set_input_as_handled()
			dispatch("style_open")
			return
		if page=="styles" and event.keycode in [KEY_LEFT,KEY_RIGHT,KEY_1,KEY_2,KEY_3,KEY_ENTER,KEY_KP_ENTER]:
			get_viewport().set_input_as_handled()
			if event.keycode in [KEY_ENTER,KEY_KP_ENTER]:dispatch("style_buy")
			elif event.keycode==KEY_RIGHT:dispatch("style_select",(path_pick+1)%3)
			elif event.keycode==KEY_LEFT:dispatch("style_select",2 if path_pick<0 else posmod(path_pick-1,3))
			else:dispatch("style_select",event.keycode-KEY_1)
			return
		if page=="shop" and event.keycode in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN]:
			get_viewport().set_input_as_handled()
			shop_direction(event.keycode)
			return
		if page=="map" and s.phase=="map":
			var code:int=event.keycode
			if code in [KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT,KEY_ENTER,KEY_KP_ENTER] or code>=KEY_1 and code<=KEY_4:
				get_viewport().set_input_as_handled()
				navigate(code)
				return
		if page=="round":
			if tutorial<0 and event.keycode not in prefs.keys.values():
				if event.keycode==KEY_B:
					dispatch("wager26")
					get_viewport().set_input_as_handled()
					return
				if event.keycode in [KEY_Q,KEY_E] and s.route.type=="pack":
					dispatch("tactic",["target",1-s.fight.pick])
					get_viewport().set_input_as_handled()
					return
				if event.keycode in [KEY_LEFT,KEY_RIGHT,KEY_DOWN,KEY_UP]:
					dispatch({KEY_LEFT:"combos",KEY_RIGHT:"dice",KEY_DOWN:"map",KEY_UP:"shelf10"}[event.keycode])
					get_viewport().set_input_as_handled()
					return
			if event.keycode>=KEY_1 and event.keycode<=KEY_5:toggle_die(event.keycode-KEY_1)
			for k in prefs.keys:
				if prefs.keys[k]==event.keycode:
					get_viewport().set_input_as_handled()
					dispatch(k)
					return
		if page=="reward" and event.keycode in [KEY_UP,KEY_ENTER,KEY_KP_ENTER]:
			get_viewport().set_input_as_handled()
			dispatch("advance")
			return
		if page=="shop" and event.keycode>=KEY_1 and event.keycode<=KEY_5:
			var slot:int=event.keycode-KEY_1
			if slot<s.goods.size() and not s.goods[slot].sold:dispatch("claim",slot)
			get_viewport().set_input_as_handled()
			return
		if page=="offer" and event.keycode in [KEY_ENTER,KEY_KP_ENTER] and not get_viewport().gui_get_focus_owner():
			get_viewport().set_input_as_handled()
			dispatch("confirm")
			return
		if event.keycode==KEY_TAB and not get_viewport().gui_get_focus_owner() and buttons: buttons[0].grab_focus()
	if event is InputEventMouseMotion and drag:
		var pos:Vector2=get_global_transform_with_canvas().affine_inverse()*event.position
		if pos.distance_to(drag.p)>18 and not is_instance_valid(ghost):
			hide_tip()
			if drag.type=="die" and r.choosing() and not r.iced(drag.id) and not (s.locked & (1<<drag.id)):
				ghost=pic("d"+str(s.values[drag.id]),pos.x,pos.y,148,148)
			elif drag.type=="rid" and s.phase in ["map","shop","reward"]:
				ghost=pic("r"+str(drag.id),pos.x,pos.y,107,107)
			if is_instance_valid(ghost):
				ghost.z_index=40
				ghost.modulate.a=0.82
		if is_instance_valid(ghost):ghost.position=pos-ghost.size/2
	if event is InputEventMouseButton:
		var p:Vector2=get_global_transform_with_canvas().affine_inverse()*event.position
		var hit:=get_viewport().gui_get_hovered_control()

		if event.pressed and hit and hit.has_meta("die") and event.button_index==MOUSE_BUTTON_RIGHT:
			get_viewport().set_input_as_handled()
			dispatch("inspect",hit.get_meta("die"))
			return
		if event.button_index!=MOUSE_BUTTON_LEFT:return
		if event.pressed and hit:
			for kind in ["die","rid"]:
				if hit.has_meta(kind):drag={"type":kind,"id":hit.get_meta(kind),"p":p}
		elif not event.pressed and drag:
			if is_instance_valid(ghost):
				ghost.queue_free()
				ghost=null
			if p.distance_to(drag.p)>40:
				if drag.type=="die" and drag.p.y-p.y>40 and not (s.held&(1<<drag.id)):
					get_viewport().set_input_as_handled()
					toggle_die(drag.id)
				elif drag.type=="rid":
					for node in buttons:
						if node.has_meta("rid") and node.get_rect().has_point(p) and M.move(s,drag.id,false,node.get_meta("rid")):
							changed()
							break
			drag={}
