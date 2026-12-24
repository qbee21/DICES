extends "res://scripts/ui/moon22.gd"

const SHEETS=[
	[preload("res://assets/fx/hit-spark.png"),136,80,4,16,44,64],
	[preload("res://assets/fx/crit-hit.png"),216,136,5,28,84,106],
	[preload("res://assets/fx/blunt-hit.png"),128,88,5,28,64,72]
]

func hint22(id:int,asset:String,hit:Dictionary)->String:
	var f:Dictionary=s.fight
	var hp:float=f.hp[id]
	var focused:bool=f.pick==id
	var hint:=t("hp8")
	if f.hp.size()==2:
		if id==1:hint=t("weak8") if f.turn==0 else t("shield8")
		elif asset=="necro21":hint=t("revive21") if not f.get("raised21",false) else t("hp8")
		elif asset=="medic":hint=t("healing9")+("  +"+form(hit.heal) if hit.heal else "")
		elif asset=="fuse":hint=t("charge9" if f.turn%2==0 else "armed9")
		else:hint=t("thief")+" −"+str(Intent.theft(s))
	elif s.route.elite:hint=t(asset+"hint") if asset in Run.E.ELITES else t("elite")
	elif s.route.type=="boss":
		hint=t(asset+"hint") if asset in Run.Boss.HIDDEN.values() else (t("boss1stop") if asset=="boss1" else t("boss"))
		if asset in Run.E.RIVALS:
			hint=t(asset+"hint")
			if asset=="shade14" and f.last_hand>=0:
				hint=t("repeat14") if hit.repeated else t("avoid14")+"  "+t("h"+str(f.last_hand))
		match asset:
			"boss2":
				if s.tries>1:hint=t("clockOK12") if hit.timed and hit.block else t("clock12")%f.aim
			"boss3":hint=t("bounty12")+"   "+t("h"+str(Run.Combat.order_hand(s)))+"  +2"
			"boss4":
				if f.last_hand>=0 and s.tries>1:hint=t("copyGoal21")+"  ·  "+t("h"+str(f.last_hand))
				elif f.reflected:hint=t("mirrorDone12")
				elif s.tries>1 and not hit.plan.rank:hint=t("noMirror12")
				elif s.tries>1:hint=t("mirrorHit12")%form(hit.echo) if hit.echo else t("mirror12")%form(floor(P.mul(s.target,D.balance.echo_cap)))
	elif asset in Intent.SOLO:hint=t(hit.get("intent21","hp8"))
	elif f.turn==0:hint=t("fight")
	if hit.repeated:hint=t("repeat14")
	if hp==0.0:hint="✓"
	elif not hit.hp[id] and not hit.bounty:hint=t("fatal8")
	elif hit.bounty:hint="✓   "+hint
	elif hit.cracked and s.route.type!="boss" and focused:hint=t("shieldHalf12")
	return hint

func enemy8(id:int,x:float,asset:String,name8:String,hit:Dictionary)->void:
	var f:Dictionary=s.fight
	var focused:bool=f.pick==id
	var hp:float=f.hp[id]
	var limit:float=f.maxhp[id]
	var hint:=hint22(id,asset,hit)
	if moon_table():
		moon_foe(id,asset,name8,hit,hint)
		return
	var tint:Color=ATLAS_COLORS[s.route.type] if s.route.type!="pack" else (SUN if not id else BLUE)
	var edge:=tint if focused else TEAL
	if hall_image:panel(x+129,169,296,159,DIM,Color.TRANSPARENT,18)
	if f.hp.size()>1:
		var btn:=button("",x,167,427,163,"tactic",["target",id],DIM,hp>0,22)
		btn.add_theme_stylebox_override("normal",skin(Color.TRANSPARENT if hall_image else DIM,edge,21))
		btn.add_theme_stylebox_override("hover",skin(Color("8affe71c") if hall_image else PANEL,CREAM,21))
		tip(btn,t(s.route.art+"info"))
	else:panel(x,167,427,163,Color.TRANSPARENT if hall_image else DIM,edge,21)
	var img:=pic(asset,x+9,181,125,133)
	if hall_image:img.hide()
	portraits.append(img)
	if not hp:img.modulate.a=.26
	label(("› " if focused and f.hp.size()>1 else "")+name8,x+141,177,269,41,29,tint,0)
	var display:=form(hp)+"  /  "+form(limit)
	if focused and f.block>0:
		display+="   ·   "+(t("break8") if hit.pierce else t("shield8")+" "+form(hit.barrier))
	var reading:=label(display,x+141,220,267,36,24,CREAM,0)
	var current:=clampf(pow(10,P.exponent(hp)-P.exponent(limit)),0,1) if hp else 0.0
	var after:=clampf(pow(10,P.exponent(hit.hp[id])-P.exponent(limit)),0,current) if hit.hp[id] else 0.0
	panel(x+142,260,261,13,INK)
	var bar:=panel(x+142,260,261*current,13,SUN)
	bar.visible=current>0.
	var predicted:=panel(x+142,260,261*after,13,RED) if after else null
	health_bars.append([reading,bar,limit,current,predicted])
	var color:=MINT if hit.bounty or hit.timed else (SUN if hit.echo else BLUE if s.route.type=="boss" else LOW)
	var intent_text:=label(hint,x+141,279,267,39,22,color,0,true)
	if s.route.type=="boss":tip(intent_text,t("clockHelp12" if asset=="boss2" else asset+"info"))
	emblem21(id,x,hit)

func boss_badge(hit:Dictionary)->void:
	var art:String=s.route.art
	var effect:String=Run.Boss.MOVES[art][0]
	var tone:=BLUE if effect=="ice17" else Color("ff91b5")
	var btn:=button("",63,47,287,100,"book17",0,TEAL)
	btn.add_theme_stylebox_override("normal",skin(INK,tone))
	pic(effect,74,65,66,66)
	label(t("book17")+("   D" if KEY_D not in prefs.keys.values() else ""),149,56,183,36,23,tone,0)
	var warning:=t("counterI17" if s.route.get("hidden",false) else "counterII17")
	if s.tries<=1:warning=t("last8")
	elif hit.effect:warning=t("next17")+"  №"+str(hit.marked+1)
	elif s.fight.second or s.route.get("hidden",false):warning=t("counter17")+"  —"
	label(warning,149,95,183,38,22,SUN if hit.effect else CREAM,0)
	tip(btn,t(art+"stop")+"  "+t(effect+"info"))

func marks17(hit:Dictionary)->String:
	var text:=""
	if hit.cursed:text+="   /   "+t("hexhit17")
	if hit.effect:text+="   /   "+t(hit.effect)+marks21(hit)
	return text

func pack_advice()->String:
	var f:Dictionary=s.fight
	var advice:=t("snatchGoal21")%Intent.theft(s)
	if s.route.art=="necro21":advice=t("necroGoal21")
	if s.route.art=="medics":advice=t("medicshint")%form(floor(P.mul(s.target,D.balance.heal_rate)))
	if s.route.art=="sappers":advice=t("sappershint")%form(floor(P.mul(s.target,D.balance.bomb_rate)))
	if not f.hp[0] or f.get("raised21",false):advice=t("guardOnly21")
	return advice

func arena(hit:Dictionary)->void:
	portraits=[]
	health_bars=[]
	var f:Dictionary=s.fight
	var mode8:String=s.route.type
	var name8:=t(s.route.art)
	if s.route.art=="fight":name8=t("foe8")
	elif s.route.art=="elite":name8=talk.CAST[5]
	if mode8=="pack":
		var ally:String={"medics":"medic","sappers":"fuse","necro21":"necro21"}.get(s.route.art,"fight")
		enemy8(0,484,"thief" if ally=="fight" else ally,t("thief" if ally=="fight" else ally),hit)
		enemy8(1,930,"guard",t("guard"),hit)
	else:enemy8(0,484,s.route.art,name8,hit)
	var msg:=t("none8")
	if s.tries<=1:msg=t("last8")
	if hit.block:msg=t("shield8")+"   +"+form(hit.block)
	if hit.tax:msg=("" if not hit.block else msg+"    /    ")+"−"+str(hit.tax)+" "+t("steal8")
	if hit.heal:msg=t("healing9")+" +"+form(hit.heal)+"   /   "+msg
	if hit.tax or hit.block or hit.heal:msg=t("reply8")+"   "+msg
	if hit.hp.max()<=0:msg=t("fatal8")
	if hit.loss>0 and not hit.cursed:msg=t("shade22" if hit.get("elements22",{}).get("dark",false) else "curse8")+" −"+form(hit.loss)+"   /   "+msg
	if hit.effect:msg+="   /   "+t(hit.effect)+marks21(hit)
	if hit.get("interrupt21",false):msg=t("interrupt21")+("   ·   "+msg if hit.block or hit.effect else "")
	if hit.has("copy21"):msg=t("copy21")+"   ·   "+msg
	if hit.has("revived21"):msg=t("raised21")+"   +"+form(hit.hp[hit.revived21])
	if Run.Combat.final_duel(s):
		wager_panel(hit)
	elif mode8=="boss":
		var flip:bool=bool(f.turn%2)
		for j in 3:
			var x:=930+j*146
			var marked:bool=f.flip==j if flip else bool(f.mask&(1<<j))
			var enabled:bool=s.tries>1 and (s.flips>0 if flip else j!=0)
			var n:=button("",x,169,135,156,"tactic",["flip" if flip else "pin",j],TEAL,enabled)
			n.add_theme_stylebox_override("normal",skin(VELVET if moon_table() else PANEL,MINT if marked else (BRASS if moon_table() else TEAL)))
			if moon_table():n.add_theme_stylebox_override("disabled",skin(VELVET,Color("86629c")))
			pic("d"+str(f.cast[j]),x+32,177,72,72)
			var result:=t("fixed8") if j==0 and not flip else t("pinned8") if marked and not flip else "› "+str(hit.plan.out[j])
			if flip and not marked:result="↻ "+str(7-f.cast[j])
			label(result if s.tries>1 else "—",x+5,250,125,39,25,MINT if marked else (SUN if enabled else LOW))
			label(["Z","X","V"][j] if enabled else "",x+8,289,119,30,19,LOW)
			tip(n,t("fliphelp8" if flip else "pinhelp8"))
		var act:=t("flip8")+"  ×"+str(s.flips) if flip else t("pin8")+"  ·  X / V"
		if s.tries<=1:act=t("last8")
		panel(1372,167,472,163,VELVET if moon_table() else DIM,BRASS if moon_table() else TEAL)
		if s.tries>1:act+="   /   "+t("rank17"+str(hit.plan.rank))
		label(act,1388,176,437,41,25,MINT)
		label(t("atk8")+"   +%d%%"%int(round(100*D.balance.focus_rate*hit.plan.charge))+"     /     "+" · ".join(hit.plan.out),1388,221,437,44,26,SUN)
		var reply:=label(msg,1388,268,437,47,24,SUN if hit.effect or hit.cursed else CREAM)
		if hit.effect:tip(reply,t(s.route.art+"stop")+"  "+t(hit.effect+"info"))
	elif mode8=="pack":
		if moon_table():return
		panel(1372,167,472,163,VELVET if moon_table() else DIM,BRASS if moon_table() else TEAL)
		var advice:=pack_advice()
		label(advice,1390,175,436,86,24,LOW,0,true,true)
		label(msg,1390,267,436,45,24,SUN,0)
	else:
		var secret:String=s.route.get("secret","")
		var w:=559 if secret else 870
		if moon_table():
			secret=""
			w=698
			gilt("plate",935,142,743,179)
		else:panel(930,167,914,163,DIM,TEAL)
		if mode8=="fight":solo21(hit,w)
		else:
			var affix:String=s.route.get("affix21","")
			var rule:=t(s.route.art+"info" if s.route.art in Run.E.ELITES else mode8+"info")
			if affix:
				var title:=label(t(affix)+"    ·    "+msg,951,173,w,46,26,SUN,0)
				tip(title,t(affix+"info"))
				label(rule+"  "+t(affix+"info"),951,220,w,100,23,CREAM,0,true,true)
			else:
				label(rule,951,181,w,79,26,LOW,0,true,true)
				label(msg,951,264,w,48,29,SUN,0)
		if secret:
			var ready:=Run.E.unlocked(s)
			var mark:=MINT if ready else (RED if secret=="crypt14" else SUN)
			var box:=panel(1525,178,302,139,INK,mark)
			pic(secret,1637,185,76,76)
			var detail:=t("cryptOpen14" if ready else "cryptLost14")
			if secret=="tower14":detail=t("towerReady14") if ready else t("towerCount14")+"  %d/2"%s.side.rerolls
			label(detail,1536,266,280,40,22,mark)
			tip(box,t(secret+"hint")+"\n"+t(secret+"info"))

func wager_panel(hit:Dictionary)->void:
	var f:Dictionary=s.fight
	var titles:=["wagerPower","wagerCash","wagerClean"]
	for j in 3:
		var x:=930+j*146
		var active:bool=f.wager==j
		var matches:=Run.Combat.matches_face(r.preview,f.cast[j])
		var edge:=MINT if active and matches else (SUN if active else TEAL)
		var btn:=button("",x,169,135,156,"tactic",["wager",j],TEAL)
		btn.add_theme_stylebox_override("normal",skin(VELVET if moon_table() else PANEL,edge))
		pic("d"+str(f.cast[j]),x+34,177,67,67)
		label(t(titles[j]),x+6,248,123,37,22,MINT if matches else CREAM)
		label(["Z","X","V"][j]+("  ✓" if active else ""),x+7,283,121,36,22,SUN if active else LOW)
		tip(btn,t("wagerHelp"))
	panel(1372,167,472,163,VELVET if moon_table() else DIM,BRASS if moon_table() else TEAL)
	label(t("wagerTitle"),1389,173,437,43,26,SUN)
	var msg:=t("wagerPick")
	if f.wager>=0:
		msg=t("wagerNeed")%f.cast[f.wager] if hit.matched<0 else t("wagerMatch")+"   "+t(titles[f.wager])
		if hit.matched==2 and not s.bolts:msg=t("wagerEmpty")
	label(msg,1388,214,439,64,23,CREAM,1,true,true)
	var result:=t("fatal8") if hit.hp.max()<=0 else t("wagerLeft")+"   "+form(hit.hp[0])
	if hit.loss:result+="   /   "+t("shade22" if hit.get("elements22",{}).get("dark",false) else "curse8")+" −"+form(hit.loss)
	label(result,1388,280,438,40,23,MINT if hit.hp.max()<=0 else LOW)

const Reply=preload("res://scripts/ui/reply.gd")
const Strike=preload("res://scripts/ui/strike.gd")
const Clash=preload("res://scripts/ui/clash20.gd")
const Stage20=preload("res://scripts/ui/stage20.gd")
var stage20:Stage20

func response20(fx:Clash)->String:
	var hit:=fx.reply
	var parts:=PackedStringArray()
	if hit.hp.max()<=0:
		if fx.excess:return t("excess21")
		return t("ko21" if fx.art in Run.Boss.MOVES else "fatal8")
	if hit.has("revived21"):return t("raised21")+"   +"+form(hit.hp[hit.revived21])
	if hit.get("interrupt21",false):parts.append(t("interrupt21"))
	if hit.has("copy21"):parts.append(t("copy21"))
	var elements:Dictionary=hit.get("elements22",{})
	if elements:
		if elements.shock:parts.append(t("shock22"))
		if elements.arc:parts.append(t("arc22")+" +"+form(elements.arc))
		if elements.series>=5:parts.append(t("nerve22"))
	if fx.actors[fx.picked].blocked:parts.append(t("hitstop20"))
	elif fx.shielded and hit.pierce:parts.append(t("break8"))
	if fx.actors.size()==2 and fx.actors[1-fx.picked].dealt:parts.append(t("spill20"))
	if fx.actors[fx.picked].phase:parts.append(t("phase17")+" II")
	if hit.heal:parts.append(t("healing9")+" +"+form(hit.heal))
	if hit.effect:parts.append(t(hit.effect)+marks21(hit))
	if hit.tax:parts.append("−"+str(hit.tax)+" "+t("steal8"))
	if hit.block:parts.append(t("shield8")+" +"+form(hit.block))
	if parts.is_empty() and hit.bounty:return "+"+str(hit.bounty)+" "+t("chips")
	return "   ·   ".join(parts)

func impact8(old:Dictionary,art:String,p:Dictionary,seconds:float,heavy:bool,tally=null)->void:
	if portraits.is_empty() or old.hp.size()!=portraits.size():return
	var hit:Dictionary=r.last.attack
	var fx:=Clash.new()
	fx.name="Clash"
	fx.moon=moon_table()
	fx.z_index=13
	layer.add_child(fx)
	fx.plan(old,hit,art,heavy,prefs.speed in [0,3] and not p.is_empty())
	if moon_table():
		for i in fx.actors.size():
			var actor:Dictionary=fx.actors[i]
			actor.origin=Hall.spot22(i,fx.actors.size()>1,art in Run.Boss.MOVES)
			if not fx.full:actor.dest=actor.origin
			actor.start_size=62.
	choreograph21(fx,hit)
	fx.bars=health_bars
	fx.portraits=portraits
	fx.particles=prefs.particles
	fx.flash=prefs.flash
	if hall_image and hall.cast.size()==portraits.size():
		if not stage20:
			stage20=Stage20.new()
			add_child(stage20)
		stage20.take(hall)
		fx.stage=stage20
		if fx.full and not moon_table():
			for i in portraits.size():
				var icon:TextureRect=portraits[i]
				panel(icon.position.x,icon.position.y,125,133,INK,TEAL,14).z_index=1
				icon.z_index=2
				icon.visible=true
				icon.modulate=Color(.76,.83,.85,1.) if old.hp[i]>0 else Color(.3,.3,.3,1.)
		var front:=TextureRect.new()
		front.texture=stage20.get_texture()
		put(front,Stage20.CORNER.x,Stage20.CORNER.y,Stage20.AREA.x,Stage20.AREA.y)
		front.z_index=18
	var focus:Vector2=fx.actors[old.pick].dest
	var lead:float=tally.lead if tally else 0.
	if fx.retaliate_only:
		fx.begin(seconds)
		return
	if tally:tally.launch_number(self,focus,seconds)
	if prefs.particles:
		var strike:=Strike.new()
		layer.add_child(strike)
		strike.start(s.dice,die_nodes,p,focus,seconds,fx.shielded and not hit.pierce and hit.damage>0,prefs.flash,lead)
		strike.attune22(s.get("elements22",[]),hit.get("elements22",{}))
		fx.tint=Color("87eaff") if fx.actors[old.pick].blocked else strike.hue
		for a in fx.actors:
			if a.dead and fx.full:continue
			if not a.dead and (not hit.effect or not a.alive):continue
			var ice:bool=hit.effect=="ice17" or (a.dead and art in ["boss1","boss2","glass14","hound14","winter17","warden14","pack","medics","sappers"])
			var counter:=Reply.new()
			layer.add_child(counter)
			var end:Vector2=a.dest if a.dead else die_nodes[hit.marked].position+die_nodes[hit.marked].size*.5
			var source:Vector2=a.dest
			if not a.dead and fx.full:
				source+=Vector2(70,-68)
				if not moon_table() and Rect2(1096,404,786,355).has_point(end):
					var ribbon:=layer.get_node("Tally") as Panel
					var fade:=ribbon.create_tween()
					fade.tween_interval(lead+seconds*.64)
					fade.tween_property(ribbon,"modulate:a",.09,seconds*.16)
			counter.start(source,end,ice,a.dead,seconds,a.time,hit.effect=="poison21",lead)
			if not a.dead and hit.has("extra21"):
				var snow:=Reply.new()
				layer.add_child(snow)
				var target:TextureRect=die_nodes[hit.extra21]
				snow.start(source,target.position+target.size*.5,true,false,seconds,a.time,false,lead)
	if fx.full:
		var message:=response20(fx)
		if message:
			var badge:=label(message,1160,665,520 if moon_table() else 660,62,29,fx.text_color)
			badge.add_theme_stylebox_override("normal",skin(VELVET if moon_table() else INK,fx.text_color,14,2))
			badge.z_index=27
			fx.banner=badge
	var style:=2 if fx.shielded else (1 if heavy else 0)
	var break_kind:int=fx.break_kind
	fx.on_contact=func():
		if tally and hit.damage>0:sounds.cue24("slam",0,tally.strength)
		sounds.impact(heavy,old.block>0. and not hit.pierce,break_kind)
		if hall_image and prefs.shake and heavy and hit.damage>0:hall.kick_camera()
		if prefs.flash and prefs.particles and hit.damage>0:contact20(style,focus,seconds)
	fx.begin(seconds,lead)

func contact20(style:int,point:Vector2,seconds:float)->void:
	var data:Array=SHEETS[style]
	var sprite:=Sprite2D.new()
	sprite.texture=data[0]
	sprite.hframes=data[3]
	sprite.vframes=ceili(float(data[4])/data[3])
	sprite.centered=false
	sprite.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.position=point-Vector2(data[5],data[6])*1.5
	sprite.scale=Vector2(1.5,1.5)
	sprite.z_index=21
	layer.add_child(sprite)
	var fx:=sprite.create_tween()
	fx.tween_method(func(frame:int):sprite.frame=frame,0,data[4]-1,seconds*.38)
	fx.tween_callback(sprite.queue_free)

func reply_summary(hit:Dictionary)->String:
	if hit.hp.max()<=0:
		if hit.prize:return t("fatal8")+"   "+t("wagerCash")
		if hit.cleared:return t("fatal8")+"   "+t("wagerClean")
		return t("fatal8")
	if hit.loss>0:return t("shade22" if hit.get("elements22",{}).get("dark",false) else "curse8")+" −"+form(hit.loss)+"   ›   "+form(hit.bank)
	if not hit.block and not hit.tax:return t("none8")+marks17(hit)
	return t("shield8")+" "+form(hit.block)+("   /   −%d "%hit.tax+t("steal8") if hit.tax else "")+marks17(hit)

func exchange_page()->void:
	header(t("exchangeTitle9"))
	var current:=r.forecast()
	var incoming:int=s.fight.cast[0]
	panel(76,154,1768,205,DIM,TEAL,26,8)
	pic(s.route.art,101,168,173,170)
	pic("d"+str(incoming),303,198,112,112)
	label(t(s.route.art)+"     /     "+t("trades12")+"  "+str(Run.T.exchanges(s)-s.fight.trades),470,179,846,49,34,MINT,0)
	label(t("tradeHelp12" if 72 in s.stats.trophies else "exchangeHelp9"),470,230,850,105,25,CREAM,0,true,true)
	panel(1366,179,439,155,INK)
	label(t("exchangeNow9"),1386,191,399,39,23,LOW)
	label(t("dam8")+"   "+form(current.net),1386,235,399,44,33,CREAM)
	label(reply_summary(current)+("   /   +2" if current.bounty else ""),1386,282,399,36,23,BLUE)
	label(t("exchangeAfter9").to_upper(),81,388,1758,49,29,LOW)
	for i in s.values.size():
		var x:int=76+i*358
		var option:=r.exchange_preview(i)
		var good:bool=not option.is_empty()
		var tint:=TEAL
		if good:tint=MINT if option.hit.bank>current.bank else SUN
		panel(x,459,336,372,PANEL if good else DIM,tint,23,8)
		label(t("exchangeGive9"),x+21,480,118,40,22,LOW)
		label(t("exchangeGet9"),x+196,480,119,40,22,LOW)
		pic("d"+str(s.values[i]),x+27,526,108,108)
		label("›",x+138,543,60,67,48,tint)
		pic("d"+str(incoming),x+202,526,108,108)
		if good:
			label(t("h"+str(option.hand.id)),x+15,652,306,42,27,CREAM)
			label(t("dam8")+"   "+form(option.hit.net),x+14,700,308,54,38,tint)
			label(reply_summary(option.hit)+("   /   +2" if option.hit.bounty else ""),x+13,768,310,40,24,BLUE)
		else:
			var reason:="frost17" if r.iced(i) else "held9" if (s.held|s.locked)&(1<<i) else ("equal9" if s.values[i]==incoming else "invalid9")
			label(t(reason),x+19,654,298,131,28,LOW,1,true,true)
		button(str(i+1)+"   ·   "+t("exchange9"),x,855,336,79,"trade9",i,tint,good,31)
	button(t("cancel9"),764,969,392,61,"back",0,TEAL,true,24)
