extends "res://scripts/ui/atlas.gd"

var portraits:Array=[]
var health_bars:Array=[]
const SHEETS=[
	[preload("res://assets/fx/hit-spark.png"),136,80,4,16,44,64],
	[preload("res://assets/fx/crit-hit.png"),216,136,5,28,84,106],
	[preload("res://assets/fx/blunt-hit.png"),128,88,5,28,64,72]
]

func enemy8(id:int,x:float,asset:String,name8:String,hit:Dictionary)->void:
	var f:Dictionary=s.fight
	var focused:bool=f.pick==id
	var hp:float=f.hp[id]
	var limit:float=f.maxhp[id]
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
	health_bars.append([reading,bar,limit])
	if after:panel(x+142,260,261*after,13,RED)
	var hint:=t("hp8")
	if f.hp.size()==2:
		if id==1:hint=t("weak8") if f.turn==0 else t("shield8")
		elif asset=="medic":hint=t("healing9")+"  +"+form(hit.heal)
		elif asset=="fuse":hint=t("charge9" if f.turn%2==0 else "armed9")
		else:hint=t("thief")+" −2"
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
				if f.reflected:hint=t("mirrorDone12")
				elif s.tries>1 and not hit.plan.rank:hint=t("noMirror12")
				elif s.tries>1:hint=t("mirrorHit12")%form(hit.echo) if hit.echo else t("mirror12")%form(floor(P.mul(s.target,D.balance.echo_cap)))
	elif f.turn==0:hint=t("fight")
	if hit.repeated:hint=t("repeat14")
	if hp==0.0:hint="✓"
	elif not hit.hp[id] and not hit.bounty:hint=t("fatal8")
	elif hit.bounty:hint="✓   "+hint
	elif hit.cracked and s.route.type!="boss" and focused:hint=t("shieldHalf12")
	var color:=MINT if hit.bounty or hit.timed else (SUN if hit.echo else BLUE if s.route.type=="boss" else LOW)
	var intent_text:=label(hint,x+141,279,267,39,22,color,0,true)
	if s.route.type=="boss":tip(intent_text,t("clockHelp12" if asset=="boss2" else asset+"info"))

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
	if hit.effect:text+="   /   "+t(hit.effect)+" №"+str(hit.marked+1)
	return text

func arena(hit:Dictionary)->void:
	portraits=[]
	health_bars=[]
	var f:Dictionary=s.fight
	var mode8:String=s.route.type
	var name8:=t(s.route.art)
	if mode8=="fight":name8=t("foe8")
	if mode8=="pack":
		var ally:String={"medics":"medic","sappers":"fuse"}.get(s.route.art,"fight")
		enemy8(0,484,ally,t("thief" if ally=="fight" else ally),hit)
		enemy8(1,930,"guard",t("guard"),hit)
	else:enemy8(0,484,s.route.art,name8,hit)
	var msg:=t("none8")
	if s.tries<=1:msg=t("last8")
	if hit.block:msg=t("shield8")+"   +"+form(hit.block)
	if hit.tax:msg=("" if not hit.block else msg+"    /    ")+"−"+str(hit.tax)+" "+t("steal8")
	if hit.heal:msg=t("healing9")+" +"+form(hit.heal)+"   /   "+msg
	if hit.tax or hit.block or hit.heal:msg=t("reply8")+"   "+msg
	if hit.hp.max()<=0:msg=t("fatal8")
	if hit.loss>0 and not hit.cursed:msg=t("curse8")+" −"+form(hit.loss)+"   /   "+msg
	if hit.effect:msg+="   /   "+t(hit.effect)+" №"+str(hit.marked+1)
	if Run.Combat.final_duel(s):
		wager_panel(hit)
	elif mode8=="boss":
		var flip:bool=bool(f.turn%2)
		for j in 3:
			var x:=930+j*146
			var marked:bool=f.flip==j if flip else bool(f.mask&(1<<j))
			var enabled:bool=s.tries>1 and (s.flips>0 if flip else j!=0)
			var n:=button("",x,169,135,156,"tactic",["flip" if flip else "pin",j],TEAL,enabled)
			n.add_theme_stylebox_override("normal",skin(PANEL,MINT if marked else TEAL))
			pic("d"+str(f.cast[j]),x+32,177,72,72)
			var result:=t("fixed8") if j==0 and not flip else t("pinned8") if marked and not flip else "› "+str(hit.plan.out[j])
			if flip and not marked:result="↻ "+str(7-f.cast[j])
			label(result if s.tries>1 else "—",x+5,250,125,39,25,MINT if marked else (SUN if enabled else LOW))
			label(["Z","X","V"][j] if enabled else "",x+8,289,119,30,19,LOW)
			tip(n,t("fliphelp8" if flip else "pinhelp8"))
		var act:=t("flip8")+"  ×"+str(s.flips) if flip else t("pin8")+"  ·  X / V"
		if s.tries<=1:act=t("last8")
		panel(1372,167,472,163,DIM,TEAL)
		if s.tries>1:act+="   /   "+t("rank17"+str(hit.plan.rank))
		label(act,1388,176,437,41,25,MINT)
		label(t("atk8")+"   +%d%%"%int(round(100*D.balance.focus_rate*hit.plan.charge))+"     /     "+" · ".join(hit.plan.out),1388,221,437,44,26,SUN)
		var reply:=label(msg,1388,268,437,47,24,SUN if hit.effect or hit.cursed else CREAM)
		if hit.effect:tip(reply,t(s.route.art+"stop")+"  "+t(hit.effect+"info"))
	elif mode8=="pack":
		panel(1372,167,472,163,DIM,TEAL)
		var advice:=t("packhint")
		if s.route.art=="medics":advice=t("medicshint")%form(floor(P.mul(s.target,D.balance.heal_rate)))
		if s.route.art=="sappers":advice=t("sappershint")%form(floor(P.mul(s.target,D.balance.bomb_rate)))
		label(advice,1390,175,436,86,24,LOW,0,true,true)
		label(msg,1390,267,436,45,24,SUN,0)
	else:
		panel(930,167,914,163,DIM,TEAL)
		var secret:String=s.route.get("secret","")
		var w:=559 if secret else 870
		label(t(s.route.art+"info" if s.route.art in Run.E.ELITES else mode8+"info"),951,181,w,79,26,LOW,0,true,true)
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
		btn.add_theme_stylebox_override("normal",skin(PANEL,edge))
		pic("d"+str(f.cast[j]),x+34,177,67,67)
		label(t(titles[j]),x+6,248,123,37,22,MINT if matches else CREAM)
		label(["Z","X","V"][j]+("  ✓" if active else ""),x+7,283,121,36,22,SUN if active else LOW)
		tip(btn,t("wagerHelp"))
	panel(1372,167,472,163,DIM,TEAL)
	label(t("wagerTitle"),1389,173,437,43,26,SUN)
	var msg:=t("wagerPick")
	if f.wager>=0:
		msg=t("wagerNeed")%f.cast[f.wager] if hit.matched<0 else t("wagerMatch")+"   "+t(titles[f.wager])
		if hit.matched==2 and not s.bolts:msg=t("wagerEmpty")
	label(msg,1388,214,439,64,23,CREAM,1,true,true)
	var result:=t("fatal8") if hit.hp.max()<=0 else t("wagerLeft")+"   "+form(hit.hp[0])
	if hit.loss:result+="   /   "+t("curse8")+" −"+form(hit.loss)
	label(result,1388,280,438,40,23,MINT if hit.hp.max()<=0 else LOW)

const Reply=preload("res://scripts/ui/reply.gd")
const Strike=preload("res://scripts/ui/strike.gd")

func impact8(id:int,p:Dictionary,seconds:float,shield_broken:bool)->void:
	if id>=portraits.size() or not is_instance_valid(portraits[id]):return
	var enemy:TextureRect=portraits[id]
	var anchor:=enemy.position+enemy.size*0.5
	var style:=1 if p.id>=4 else 0
	var hit:Dictionary=r.last.attack
	var fatal:bool=hit.hp[id]<=0
	var ice:bool=hit.effect=="ice17" or (fatal and s.route.art in ["boss1","boss2","glass14","hound14","winter17","warden14","pack","medics","sappers"])
	if hall_image and id<hall.cast.size():
		hall.cast[id].casting=not hit.effect.is_empty()
		hall.cast[id].cold=ice
	if prefs.particles and (fatal or hit.effect):
		var reply:=Reply.new()
		layer.add_child(reply)
		reply.start(anchor,anchor if fatal else die_nodes[hit.marked].position+die_nodes[hit.marked].size*.5,ice,fatal,seconds)
	if prefs.particles and hit.damage>0:
		var strike:=Strike.new()
		layer.add_child(strike)
		strike.start(s.dice,die_nodes,p,anchor,seconds,shield_broken,prefs.flash)
		match strike.kind:
			Strike.Kind.FIRE:style=1
			Strike.Kind.ARC:style=0
			Strike.Kind.STEEL:style=2
	var display:Label=health_bars[id][0]
	var bar:Panel=health_bars[id][1]
	var limit:float=health_bars[id][2]
	var hp:float=r.last.attack.hp[id]
	var final_reading:=form(hp)+"  /  "+form(limit)
	var ratio:=clampf(pow(10,P.exponent(hp)-P.exponent(limit)),0,1) if hp else 0.
	var drain:=bar.create_tween()
	drain.tween_interval(seconds*.32)
	drain.tween_callback(func():
		display.text=final_reading
		display.add_theme_font_size_override("font_size",fit(HEAD,final_reading,24,263))
	)
	drain.tween_property(bar,"size:x",ratio*261.,seconds*.4).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	var tw:=enemy.create_tween()
	tw.tween_interval(seconds*.32)
	if hall_image:
		var heavy:bool=p.id>=7 or r.last.score>=P.mul(.5,s.target)
		tw.tween_callback(hall.punch.bind(id,heavy,r.last.attack.hp[id]<=0,seconds*.64,1. if prefs.shake else 0.))
	tw.tween_property(enemy,"rotation",-.22,seconds*.13)
	tw.parallel().tween_property(enemy,"scale",Vector2(1.2,.82),seconds*.13)
	if fatal:
		tw.tween_property(enemy,"rotation",-.9 if ice else 3.8,seconds*.48)
		tw.parallel().tween_property(enemy,"scale",Vector2(.23,.23),seconds*.48)
		tw.parallel().tween_property(enemy,"modulate:a",0.,seconds*.48)
	elif hit.effect:
		tw.tween_property(enemy,"position",enemy.position+Vector2(24,16),seconds*.16)
		tw.parallel().tween_property(enemy,"rotation",.21,seconds*.16)
		tw.tween_property(enemy,"position",enemy.position,seconds*.31)
		tw.parallel().tween_property(enemy,"rotation",0.,seconds*.31)
		tw.parallel().tween_property(enemy,"scale",Vector2.ONE,seconds*.31)
	else:
		tw.tween_property(enemy,"rotation",0.0,seconds*.45)
		tw.parallel().tween_property(enemy,"scale",Vector2.ONE,seconds*.45)
	if not prefs.particles or not prefs.flash:return
	var data:Array=SHEETS[style]
	var sprite:=Sprite2D.new()
	sprite.texture=data[0]
	sprite.hframes=data[3]
	sprite.vframes=ceili(float(data[4])/data[3])
	sprite.centered=false
	sprite.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.position=anchor-Vector2(data[5],data[6])*2
	sprite.scale=Vector2(2,2)
	sprite.z_index=21
	sprite.visible=false
	layer.add_child(sprite)
	var fx:=sprite.create_tween()
	fx.tween_interval(seconds*.32)
	fx.tween_callback(sprite.show)
	fx.tween_method(func(frame:int):sprite.frame=frame,0,data[4]-1,seconds*.62)

func reply_summary(hit:Dictionary)->String:
	if hit.hp.max()<=0:
		if hit.prize:return t("fatal8")+"   "+t("wagerCash")
		if hit.cleared:return t("fatal8")+"   "+t("wagerClean")
		return t("fatal8")
	if hit.loss>0:return t("curse8")+" −"+form(hit.loss)+"   ›   "+form(hit.bank)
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
	label(t("dam8")+"   "+form(current.damage),1386,235,399,44,33,CREAM)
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
			label(t("dam8")+"   "+form(option.hit.damage),x+14,700,308,54,38,tint)
			label(reply_summary(option.hit)+("   /   +2" if option.hit.bounty else ""),x+13,768,310,40,24,BLUE)
		else:
			var reason:="frost17" if r.iced(i) else "held9" if (s.held|s.locked)&(1<<i) else ("equal9" if s.values[i]==incoming else "invalid9")
			label(t(reason),x+19,654,298,131,28,LOW,1,true,true)
		button(str(i+1)+"   ·   "+t("exchange9"),x,855,336,79,"trade9",i,tint,good,31)
	button(t("cancel9"),764,969,392,61,"back",0,TEAL,true,24)
