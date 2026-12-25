extends "res://scripts/ui/heat_ui26.gd"

const Momentum22=preload("res://scripts/ui/momentum22.gd")
const Tray=preload("res://scripts/ui/dice_tray.gd")
const TrayScene=preload("res://scenes/dice_tray.tscn")
const Toss=preload('res://scripts/ui/toss.gd')
const CupThrow=preload("res://scripts/ui/cup_throw.gd")
var opening_cup:CupThrow
var toss:=Toss.new()
var tray:Tray
var tray_view:SubViewport
var tray_image:TextureRect
var ornaments:Array=[]

func table_surface()->void:
	if hall_image:
		panel(481,344,1368,47,DIM,RIM,14)
	elif prefs.tray3d:panel(484,346,1360,445,Color(INK,.1),RIM,5)
	else:panel(484,346,1360,445,Color("303137",.78),RIM,29)

func display_dice(values:Array,choosing:bool)->void:
	if not tray:
		tray_view=SubViewport.new()
		tray_view.size=Tray.SIZE
		tray_view.transparent_bg=true
		tray_view.own_world_3d=true
		tray_view.msaa_3d=Viewport.MSAA_2X
		tray_view.gui_disable_input=true
		add_child(tray_view)
		tray=TrayScene.instantiate()
		tray.toss=toss
		tray_view.add_child(tray)
	tray_image=TextureRect.new()
	tray_image.texture=tray_view.get_texture()
	put(tray_image,Tray.ORIGIN.x,Tray.ORIGIN.y,Tray.SIZE.x,Tray.SIZE.y)
	tray.quality=prefs.materials
	tray.reflections=prefs.reflections
	tray.animated=not prefs.reduced and prefs.speed!=2
	tray.present(values,s.held,s,choosing)

func polish(die:TextureRect,style:int,mark:int,v:int)->void:
	Tray.Art.polish(die,style,mark,prefs.materials,not prefs.reduced and prefs.speed!=2,prefs.reflections,v)

func board() -> void:
	var p:=r.preview
	var choosing:=r.choosing()
	var duel:=moon_table()
	var prediction:Dictionary=r.forecast() if duel else {}
	if moon_table():
		moon_header()
		moon_left()
		moon_right(prediction)
	else:traditional_board(p,choosing)
	var title:=t("empty")
	var tint:=CREAM
	if choosing:
		title=(t("thousand") if p.id==8 and p.resolved[0]==1 else t("h"+str(p.id)))+"    +"+form(p.score)
		if r.last.get("event")=="rescue":title=t("rescue")
		if r.can_roll(true):
			title+="   /   HOT DICE"
			tint=SUN
	elif r.last.get("event")=="bust":
		title=t("bust")
		if r.last.loss>0: title+="   −"+form(r.last.loss)
		tint=RED
		if r.last.risk and not duel:label(t("needed")+"    /    "+t("risk"+str(r.last.risk)),944,301,611,35,22,RED)
	elif r.last.get("event")=="bank":
		title="+"+form(r.last.attack.net)
		tint=MINT
	if duel and choosing and Intent.poisoned(s.fight,p):
		title+="   /   "+t("poisonLoss21")
		tint=ACID21
	var summary_line:=t("streak")+"  +"+str(s.streak)+("   ×"+form(P.power(2,s.doubles)) if s.doubles else "")+"     "+t("temp")+"  "+form(s.temp)+"     "+t("safe")+"  "+form(s.defer)
	if duel:
		arena(prediction)
		var procs:=0
		if choosing:
			for rid in s.stats.trophies:
				var key:="r"+str(rid)
				var active:bool=rid==74 and prediction.cracked
				for e in p.log:
					if e[0]==key:active=true
				if active:
					procs+=1
					var icon:=pic(key,655-48*procs,324,43,43)
					tip(icon,info(key))
					item_nodes[key]=icon
		moon_value(title,summary_line,choosing,p,prediction)
	else:
		label(title,487,185,1342,84,55,tint)
		label(summary_line,774,257,800,48,24,LOW)
		table_surface()
		if choosing and tutorial<0:
			var full:=Heat.full(s)
			var heat:=t("heat26")+"   %d/%d"%[Heat.value(s),Heat.limit(s)]
			tip(label(heat,510,354,310,34,21,RED if full else MINT),t("heatHelp26"))
			label(t("stop26" if full else "holdGuide"),824,354,660,34,21,LOW)
			if Heat.can_cool(s):button(t("cool26"),1495,349,151,46,"cool26",0,MINT,true,18)
			if Heat.can_extend(s):button(t("extend26"),1654,349,190,46,"extend26",0,SUN,true,18)
		else:label(t("holdGuide"),509,354,1305,34,21,LOW)
	table_dice(choosing,duel)
	if moon_table():moon_controls(choosing,prediction)
	else:legacy_controls(choosing,duel,prediction)

func risk_line(choosing:bool,duel:bool,hit:Dictionary={})->void:
	var moon:=moon_table()
	var odds:Dictionary=Run.Risk.odds(s,r.next_risk()) if choosing and r.can_roll() else {}
	if choosing and moon:heat_bar26(odds,hit)
	if choosing and r.can_roll():
		var grade:=r.next_risk()
		var extra:=Heat.bonus(Heat.value(s)+1)
		var gain:="+"+str(int(D.balance.risk[grade])+extra)
		if grade==4:
			gain="×2" if r.can_double(odds) else t("safe26")
			if extra:gain+=" +"+str(extra)
		if s.rule==4:gain="—"
		var col:Color=[MINT,MINT,SUN,RED,RED][grade]
		if moon:paint(536,807,645,66,Color("19191db8"))
		else:
			for k in 5:panel(498+k*32,817,27,12,col if k<=grade else TEAL)
		var bar:=label(t("risk")+" "+str(grade+1)+"   /   "+t("risk"+str(grade))+"   "+gain,567 if moon else 700,815 if moon else 797,346 if moon else 551,49,23,col,0)
		tip(bar,t("safeHelp26") if grade==4 else t("riskhelp"))
		var chance:=100.*int(odds.misses)/int(odds.outcomes)
		var pct:=("%.1f"%chance).trim_suffix(".0")
		if chance>0. and chance<.05:pct="<0.1"
		if chance>99.95 and chance<100.:pct=">99.9"
		if prefs.lang==0:pct=pct.replace(".",",")
		var warn:=t("bustOdds")+"  "+pct+"%"
		var shade:=RED if chance>=45 else (SUN if chance>=20 else MINT)
		var loss:=Run.Risk.loss(s)
		if r.insured() or S.Res19.protected_roll(s,r.preview):
			warn=t("insured10")
			shade=MINT
		elif chance and loss>0:
			warn+="    /    −"+form(loss)
		var odds_label:=label(warn,924 if moon else 1295,816 if moon else 798,229 if moon else 543,48,23,shade,2)
		odds_label.set_meta("odds",true)
		var note:=t("insurance10") if r.insured() else (t("oddsInfo10")%[odds.misses,odds.outcomes,form(loss)])
		if S.Res19.protected_roll(s,r.preview):note=t("mitigated19")
		tip(odds_label,note+"\n"+t("risknew" if grade>0 else "heldhint"))
	elif not moon_table():label(t("aim8" if duel else "rollhint") if choosing else t("hint"),485,801,1350,43,25,LOW,1,true)

func legacy_controls(choosing:bool,duel:bool,prediction:Dictionary)->void:
	risk_line(choosing,duel)
	var tut:bool=tutorial>=0
	button(t("reroll" if choosing else "throw"),486,865,424,89,"roll",0,MINT,r.can_roll() and (not tut or tutorial in [0,2]),37)
	var hot_text:=t("hot")
	if r.can_roll(true) and 95 in D.relics(s):hot_text+="   ›   "+form(r.hot_total())
	button(hot_text,934,865,400,89,"hot",0,SUN,r.can_roll(true) and (not tut or tutorial==3),35)
	board_attack(choosing,duel,prediction,tut)
	board_links(choosing,duel,tut)
	if not tut and s.contract>=0:
		var progress:=Run.C.progress(s)
		var status: String="✓" if s.side.done else ("%d/%d"%progress)
		tip(label(t("deal"+str(s.contract))+"   "+status,68,719,330,43,21,SUN),t("bonus"+str(s.contract)))
	if tutorial>=5:
		panel(460,181,1415,867,DIM,TEAL)
		pic(["normal","face","d1"][tutorial-5],1010,260,300,300)
		label(t("t"+str(tutorial)),729,585,900,165,33,CREAM,1,true,true)
		button(t(["next","face","finish"][tutorial-5]),900,825,540,95,"tut",0,MINT)

func board_attack(choosing:bool,duel:bool,prediction:Dictionary,tut:bool)->void:
	var attack:=t("hit8")+("    "+form(prediction.net) if choosing else "") if duel else t("bank")
	if duel and choosing and not prediction.damage and s.fight.block>0:attack=t("blocked10")
	var attack_button:=moon_key(attack,1236,470,"bank",choosing,true) if moon_table() else button(attack,1358,865,485,89,"bank",0,RED,choosing and (not tut or tutorial==4),36)
	if duel and choosing:
		tip(attack_button,t("damage26")%[form(prediction.damage),form(prediction.loss),form(prediction.net),form(prediction.removed)])

func board_links(choosing:bool,duel:bool,tut:bool)->void:
	var actions:=["combos","dice","map","pause"]
	if not tut:
		actions.insert(2,"shelf10")
		actions.insert(3,"trophies")
	if not tut and choosing and (51 in D.relics(s) or 89 in D.relics(s) or 56 in D.relics(s) or 57 in D.relics(s)):actions.insert(2,"tricks")
	if duel and s.route.type!="boss" and 64 in D.relics(s) and not s.fight.spent:actions.insert(2,"jam8")
	if not tut and choosing and Run.Actions19.available(s):
		actions.insert(2,"cast19")
	if moon_table():
		court_links(actions)
		return
	var step:=1376./actions.size()
	var x:=486
	var y:=985
	var h:=57
	for j in actions.size():
		var key:String=actions[j]
		if key=="cast19":
			var power_button:=button(t("cast19")+("  A" if KEY_A not in prefs.keys.values() else ""),x+j*step,y,step-12,h,"powers19",0,SUN if s.charge19 else TEAL,true,24)
			tip(power_button,t("pay19" if s.charge19 else "used19"))
		elif key=="trophies":
			var count:int=s.stats.trophies.size()
			var shortcut:="" if KEY_T in prefs.keys.values() else "   T"
			var badge:=button(t("trophies12")+"  "+str(count)+shortcut,x+j*step,y,step-12,h,key,0,TEAL,true,24)
			tip(badge,t("trophyGuide12"))
		elif key=="shelf10":
			tip(button(t(key),x+j*step,y,step-12,h,key,0,TEAL,true,24),t("navtray10"))
		elif key=="jam8":
			button(t(key)+("  ✓" if s.fight.stun else "  %d/2"%mini(2,s.side.rerolls)),x+j*step,y,step-12,h,"tactic",["jam",0],MINT if s.fight.stun else SUN,s.side.rerolls>=2 and s.tries>1,24)
		else:button(hand_title() if j==0 else t(key),x+j*step,y,step-12,h,key,0,SUN if key=="tricks" else TEAL,not tut,24)

var court_menu:Control

func court_links(actions:Array)->void:
	var y:=480
	for key in actions:
		var action:Button
		match key:
			"cast19":
				if not s.charge19:continue
				action=moon_hit(1703,y,207,64,"powers19",0)
				tip(action,t("pay19"))
			"jam8":
				action=moon_hit(1703,y,207,64,"tactic",["jam",0],s.side.rerolls>=2 and s.tries>1)
			"tricks":
				action=moon_hit(1703,y,207,64,key,0)
			_:continue
		var text:=t(key)
		if key=="jam8":text+="   %d/2"%mini(2,s.side.rerolls)
		paint(1714,y+50,178,7,SUN if not action.disabled else LOW)
		chalk(text,1711,y,190,53,35,SUN if not action.disabled else LOW)
		y+=80
	var toggle:=moon_hit(1740,889,141,127,"court_menu",0)
	toggle.set_meta("court_menu",true)
	tip(toggle,t("courtMenu"))
	for j in 3:
		paint(1761+j*4,917+j*22,96-j*6,14,CREAM)
	court_menu=Control.new()
	court_menu.name="CourtMenu"
	put(court_menu,0,0,1920,1080)
	court_menu.z_index=35
	var start:=layer.get_child_count()
	var close:=moon_hit(0,0,1920,1080,"court_menu",0)
	close.focus_mode=Control.FOCUS_NONE
	close.mouse_default_cursor_shape=Control.CURSOR_ARROW
	buttons.erase(close)
	close.add_theme_stylebox_override("hover",StyleBoxEmpty.new())
	var links:=["combos","dice","shelf10","arsenal19","trophies","map"]
	if hall_image:links.append("hall")
	var top:=868-68*links.size()
	panel(1425,top-18,455,904-top,Color("19191dfc"),Color("eac987"),8,6)
	for i in links.size():
		var key:String=links[i]
		var text:=hand_title() if key=="combos" else t(key)
		if key=="hall":text=t("hall15")
		if key=="trophies":text=t("trophies12")+"  "+str(s.stats.trophies.size())
		var link:=button(text,1440,top+i*68,425,63,key,0,Color(INK,0.),true,28)
		link.add_theme_font_override("font",chalk_font())
		link.add_theme_font_size_override("font_size",fit(chalk_font(),text,40,393))
		link.add_theme_stylebox_override("focus",skin(Color("433526"),SUN,5))
		link.add_theme_stylebox_override("hover",skin(Color("433526"),SUN,5))
		link.set_meta("court_link",key)
		link.name=key
	for child in layer.get_children().slice(start):child.reparent(court_menu,false)
	court_menu.hide()

func cup_releases(count:int)->Array[Vector3]:
	var releases:Array[Vector3]=[]
	for i in count:
		var t:=.47 if i==count-1 else .34+.026*i
		var point:=opening_cup.release_position(i,t)
		releases.append(Vector3(point.x,point.y,t))
	return releases

func flat_frame(t:float,i:int,ratio:float=1.)->void:
	var node:TextureRect=die_nodes[i]
	var pos:=toss.position(i,t)
	node.position=Vector2(pos.x,pos.y-pos.z*31.)-node.size*.5
	node.rotation=toss.yaw[i]*.66+toss.spin_2d(i,t)
	node.scale=Vector2.ONE*(.74+.05*pos.z)*ratio

# Sample the grip and both renderers on the same clock, including the handoff frame.
func cup_frame(t:float,values:Array)->void:
	opening_cup.frame(t)
	for i in values.size():
		var ratio:=toss.fly_scale(i,t)
		opening_cup.cup.set_released(i,ratio>0.)
		if not tray_image:
			die_nodes[i].visible=ratio>0.
			if ratio>0.:flat_frame(t,i,ratio)
	if tray_image:tray.frame(t,values,0)

func pour_dice(values:Array,seconds:float)->void:
	if seconds<=0.:return
	if prefs.tray3d:
		display_dice(values,true)
		tray_image.z_index=12
	for i in values.size():
		var at:=toss.centers[i]
		var node:=pic("d"+str(values[i]),at.x-84.5,at.y-84.5,169,169)
		die_nodes.append(node)
		node.hide()
		if not tray_image:
			node.z_index=12
			polish(node,s.dice[i].trait_id,s.dice[i].etch[s.faces[i]] if i<s.faces.size() else 0,values[i])
	cup_frame(0.,values)
	opening_cup.create_tween().tween_method(cup_frame.bind(values),0.,1.,seconds)

func roll_from_table(values:Array,held:int,seconds:float)->void:
	for i in die_nodes.size():
		if held&(1<<i):continue
		var node:TextureRect=die_nodes[i]
		for decoration in ornaments[i]:
			if decoration!=node:decoration.hide()
		node.texture=load("res://assets/icons/d"+str(values[i])+".svg")
		node.position=toss.centers[i]-node.size*.5
		if not tray_image:
			polish(node,s.dice[i].trait_id,s.dice[i].etch[s.faces[i]] if i<s.faces.size() else 0,values[i])
			node.modulate=Color.WHITE
			node.z_index=12
			flat_frame(0. if seconds>0. else 1.,i)
			if seconds>0.:
				node.create_tween().tween_method(flat_frame.bind(i),0.,1.,seconds)
	if tray_image:
		tray.present(values,held,s,true)
		tray.play(values,held,seconds)

func table_dice(choosing:bool,duel:bool,practice:bool=false)->void:
	var p:=r.preview
	toss.ensure(-s.stage-1 if practice else r.get_instance_id(),s.stats.rolls,4 if s.rule==2 else 5)
	if not practice and not choosing and s.side.rolls==0 and s.state==Run.State.AwaitingRoll:
		opening_cup=CupThrow.new()
		layer.add_child(opening_cup)
		opening_cup.setup(self,toss.centers.size())
		return
	if prefs.tray3d:
		var faces:Array=p.resolved if choosing else [1,2,3,4,5].slice(0,4 if s.rule==2 else 5)
		display_dice(faces,choosing)
	if choosing and s.series>=2 and prefs.particles and not prefs.reduced and prefs.speed!=2:
		var aura:=Momentum22.new()
		aura.level=s.series
		for i in toss.centers.size():
			if p.mask&(1<<i):aura.points.append(toss.centers[i])
		layer.add_child(aura)
	if s.get("shield",false) and not moon_table():pic("u8",431,356,50,50)
	for i in toss.centers.size():
		var at:=toss.centers[i]
		var x:=at.x-84.5
		var y:=at.y-84.5
		var held:=bool(s.held & (1<<i))
		var locked:=bool(s.locked & (1<<i))
		var scoring:=choosing and bool(p.mask & (1<<i))
		var d:Dictionary=s.dice[i]
		var v:int=p.resolved[i] if choosing else i+1
		var can_click:=not r.power_preview(1,i).is_empty() if practice else choosing and not locked and not r.iced(i)
		var hit:=button("",x+4,y+1,161,171,"craft20" if practice else "toggle",i,Color.TRANSPARENT,can_click)
		for state in ["normal","disabled"]: hit.add_theme_stylebox_override(state,StyleBoxEmpty.new())
		hit.add_theme_stylebox_override("hover",skin(Color.TRANSPARENT,CREAM,27))
		hit.add_theme_stylebox_override("pressed",skin(Color.TRANSPARENT,SUN,27))
		if not practice:hit.set_meta("die",i)
		var accent:=SUN if held else (MINT if scoring else TEAL)
		var begin:=layer.get_child_count()
		if scoring and p.has("resonance") and p.resonance.mask&(1<<i):
			var glow:Color=PAPER[p.resonance.family]
			panel(x+16,y+15,137,136,Color(glow,.08),Color(glow,.7),31)
		var die:=pic("d"+str(v),x,y,169,169)
		die_nodes.append(die)
		die.visible=not prefs.tray3d
		die.scale=Vector2.ONE*.74
		die.rotation=toss.yaw[i]*.66
		if not choosing:die.modulate=Color(.5,.64,.57)
		if d.trait_id:
			pic("m"+str(d.trait_id),x+117,y+1,47,47)
		var mark:int=d.etch[s.faces[i]] if choosing else 0
		if not prefs.tray3d:polish(die,d.trait_id,mark,v)
		if mark or s.joker==i and choosing:
			pic("f"+str(5 if i==s.joker else mark),x+4,y+1,47,47)
		if s.mark==i or i in s.frozen:pic("r56",x+5,y+115,44,44)
		if choosing and moon_table():
			var frozen:bool=r.iced(i) and s.route.type=="boss"
			var tint:=BLUE if frozen else (MINT if held else CREAM)
			if held:
				var ring:=gilt("ring",at.x,at.y+36,0,0,VELVET,tint)
				ring.set_meta("held_ring",i)
			if scoring:
				var outline:=Line2D.new()
				outline.position=at
				outline.points=preload("res://scripts/ui/hand_reveal.gd").contour(toss.yaw[i],prefs.tray3d,Tray.MOON_EDGE)
				outline.width=7.
				outline.antialiased=true
				outline.default_color=SUN
				layer.add_child(outline)
			var number:=chalk(str(i+1)+(" ◆" if locked else ""),at.x-39,at.y+92,78,43,40,tint)
			number.z_index=3
			paint(at.x-19,at.y+132,38,5,tint).z_index=2
		elif choosing:
			var caption:=str(i+1)
			if held and not locked:caption+="  "+t("heldKey")
			var width:=78 if locked else (132 if held else 44)
			panel(at.x-width*.5,at.y+51,width,36,accent if held or scoring else INK,accent,10,3)
			label(caption,at.x-width*.5,at.y+51,width-30 if locked else width,36,22 if held else 24,INK if held or scoring else CREAM)
			if locked:
				panel(at.x+9,at.y+56,17,21,Color.TRANSPARENT,INK,9)
				panel(at.x+6,at.y+65,23,16,INK,Color.TRANSPARENT,4)
				panel(at.x+15,at.y+69,5,8,SUN)
			if held and scoring:panel(at.x-29,at.y+87,58,4,MINT)
		if duel and (s.fight.marked==i or s.fight.get("extra21",-1)==i):
			var tone:=BLUE if r.iced(i) else (ACID21 if s.fight.effect=="poison21" else Color("ff91b5"))
			if moon_table() and s.route.type=="boss":
				# Keep the marker above the 3D face and clear of the scoring outline.
				paint(at.x-39,y-42,78,56,INK).z_index=4
				pic(s.fight.effect,at.x-26,y-40,52,52).z_index=5
			else:
				panel(x+8,y+7,153,155,Color.TRANSPARENT,tone,29)
				panel(at.x-51,y-2,102,40,INK,tone,14)
				pic(s.fight.effect,at.x-44,y-6,46,46)
				label("№"+str(i+1),at.x,y,45,36,22,tone)
			hit.set_meta("effect17",s.fight.effect)
		ornaments.append(layer.get_children().slice(begin))
		if practice:
			if can_click:tip(hit,t("cast19")+"   "+str(v)+"   ›   "+str(v%6+1))
		elif hit.has_meta("effect17"):tip(hit,boss_reply_help(s.route.art) if s.route.type=="boss" else t(s.fight.effect+"info"))
		else:tip(hit,t("die")+"  "+str(i+1)+("   ·   "+t("locked_dice") if locked else "")+"    "+str(d.faces)+"\n"+(info("f"+str(mark)) if mark else (info("m"+str(d.trait_id)) if d.trait_id else t("hint"))))

	# Reorder only after collecting each die's decorations for the next throw.
	if moon_table():
		for node in layer.get_children():
			if node.has_meta("held_ring"):
				var owner_die:TextureRect=die_nodes[node.get_meta("held_ring")]
				layer.move_child(node,tray_image.get_index() if tray_image else owner_die.get_index())

func hands_page() -> void:
	header(t("combos"))
	for i in 9:
		var y:=155+96*i
		var row:=S.combo(s,i)
		panel(123,y,1674,80,PANEL)
		for j in HANDS[i].size(): pic("d"+str(HANDS[i][j]),150+69*j,y+8,62,62)
		label(t("h"+str(i)),548,y,415,80,31,CREAM,0)
		label("LV  "+str(s.levels[i]),990,y,158,80,29,SUN)
		label(form(row[0]),1170,y,212,80,33,BLUE)
		label("× "+form(row[1]),1350,y,117,80,33,RED)
		if Run.G.evo(s,i):
			button(t("evo")+"   ↑",1490,y+8,280,58,"evolve",i,SUN)
		elif s.path[i]:
			var txt:=t("evo1"+str(s.path[i]-1))
			if s.mastery[i]:txt+="   +   "+(t("pairMaster") if i==2 and s.mastery[i]==1 else t("evo2"+str(s.mastery[i]-1)))
			label(txt,1490,y,279,80,21,MINT)
		else:label("LV 5  /  LV 10",1490,y,279,80,21,LOW)
	label("1 1 1 1 1     1 000 × 12                       6 6 6 6 6     250 × 12",170,1014,1580,51,25,LOW)

func traditional_board(p:Dictionary,choosing:bool)->void:
	panel(38,32,394,1010,DIM,TEAL,26,10)
	pic("textures/logo",101,51,266,96)
	if hall_image:
		var tour:=button("L",362,50,48,48,"hall",0,TEAL,true,22)
		tip(tour,t("hall15"))
	label(t("stage").to_upper()+"   %02d"%s.stage,66,154,338,62,43)
	var kind:String=item("c"+str(s.rule)) if s.rule else t(["normal","hard","special"][s.route.kind])
	var type_label:=label(kind,69,219,332,45,27,MINT if not s.rule else RED)
	if s.rule:
		var rule_text:=item("c"+str(s.rule),"desc")
		if s.rule==9:rule_text+="   "+t("h"+str(s.limit))
		if s.rule==8:rule_text+="   +"+str(s.shift)
		if s.muted:rule_text+="   "+item("r"+str(s.muted))
		tip(type_label,rule_text)
	panel(61,282,348,192,INK)
	label(t("saved").to_upper(),85,299,296,33,21,LOW,0)
	label(form(s.bank),84,332,298,66,49,CREAM,0)
	panel(85,410,298,12,TEAL)
	if s.bank>0: panel(85,410,298*minf(1,pow(10,P.exponent(s.bank)-P.exponent(s.target))),12,MINT)
	label(t("target")+"   "+form(s.target),83,425,300,42,25,SUN,0)
	panel(61,499,162,94,Color("285791"))
	panel(247,499,162,94,Color("a83f3c").lerp(Color("ed7733"),minf(1,s.series/7.0)))
	label(form(p.base) if choosing else "0",70,500,144,90,41)
	label("×",213,512,44,63,33)
	label(form(p.mult) if choosing else "1",256,500,144,90,41)
	label(t("total").to_upper(),64,618,342,36,23,LOW)
	label(form(r.total()),68,659,332,70,51,SUN if r.total()>=s.target else (BLUE if r.total()>=10000 else MINT))
	for i in 3:
		var y:=766+i*83
		panel(61,y,348,68,INK)
		var n:=label(t(["tries","bolts","chips"][i]),83,y,188,68,26,LOW,0)
		if i==1:
			var loss:=Run.Risk.loss(s)
			tip(n,t("burn")+("   −"+form(loss) if loss else ""))
		label([str(s.tries),str(s.bolts)+" / 3",str(s.chips)][i],270,y,112,68,33,[MINT,RED,SUN][i],2)
	inventory(38,488)
	if tutorial>=0:
		panel(466,26,1410,150,PANEL,SUN)
		label(t("t"+str(tutorial)),497,38,1090,120,31,CREAM,0,true,true)
		button(t("skip"),1605,65,235,68,"back")

func moon_value(title:String,summary_line:String,choosing:bool,p:Dictionary,hit:Dictionary)->void:
	if choosing:
		var name8:String=preload("res://scripts/ui/hand_reveal.gd").caption(self,p).title
		if Intent.poisoned(s.fight,p):name8+=" · "+t("poisonLoss21")
		var score:=chalk(name8,899,903,335,87,63)
		score.name="CourtHand"
		paint(933,984,267,11,CREAM)
		score.pivot_offset=score.size*.5
		tip(score,form(p.base)+" × "+form(p.mult)+"   ·   "+t("before8")+"  "+form(r.total())+"\n"+summary_line)
	elif r.last.get("event") in ["bust","bank"]:
		chalk(title,899,900,335,92,48)
	if p.has("resonance"):
		var z:Dictionary=p.resonance
		var text:=t("fam18"+str(z.family))+" ×"+form(z.factor)
		paint(1213,375,300,49,INK)
		var stamp:=label(text,1224,375,278,49,22,PAPER[z.family])
		stamp.set_meta("resonance18",z.count)
		tip(stamp,t("res19"+str(z.family)))
	var effects:Dictionary=hit.get("elements22",{})
	if s.series or effects:
		var msg:=t("nerve22")+"  "+str(mini(5,s.series))+"/5"
		if effects.get("bonus",0):msg+="   +"+str(effects.bonus)+"%"
		paint(694,374,284,50,INK)
		var badge:=label(msg,707,374,258,50,21,MINT)
		var note:=t("nerveInfo22")
		if effects.get("link",""):note=t(effects.link)+"   "+t(effects.link+"info")+"\n"+note
		if effects.get("arc",0):note=t("arc22")+" +"+form(effects.arc)+"\n"+note
		if "ember22" in s.get("elements22",[]):note=t("burn22")+"  "+str(s.fight.get("burn22",0))+"\n"+note
		tip(badge,note)
	if choosing and (s.temp or s.defer or s.streak or s.doubles):
		paint(235,379,423,46,INK)
		label(summary_line,251,379,391,46,21,CREAM)
	if s.route.type=="pack" and not choosing:
		paint(536,376,848,56,INK)
		label(pack_advice(),552,379,816,50,23,CREAM)
	if s.shield:pic("u8",1010,370,54,54)

func moon_controls(choosing:bool,hit:Dictionary)->void:
	risk_line(choosing,true,hit)
	var hot:=r.can_roll(true)
	var split:=hot and r.can_roll()
	if split:
		var hot_btn:=moon_key(t("hot"),658,240,"hot",true)
		tip(hot_btn,form(r.hot_total()))
	var primary:=hot and not split
	var text:=t("hot") if primary else t("reroll" if choosing else "throw")
	var roll_btn:=moon_key(text,409,249 if split else 489,"hot" if primary else "roll",primary or r.can_roll())
	if primary:tip(roll_btn,form(r.hot_total()))
	elif choosing and not r.can_roll():tip(roll_btn,t("stop26" if Heat.full(s) else "holdGuide"))
	board_attack(choosing,true,hit,false)
	board_links(choosing,true,false)
