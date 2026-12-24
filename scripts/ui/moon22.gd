extends "res://scripts/ui/threats21.gd"

const Gilt=preload("res://scripts/ui/gilt22.gd")
const VELVET=Color("19191d")
const BRASS=Color("f8b62d")
const LILAC=Color("ccc9c1")
var portraits:Array=[]
var health_bars:Array=[]

func gilt(kind:String,x:float,y:float,w:float=0,h:float=0,bg:Color=VELVET,edge:Color=BRASS)->Gilt:
	var shape:=Gilt.new()
	shape.position=Vector2(x,y)
	shape.extent=Vector2(w,h)
	shape.fill=bg
	shape.trim=edge
	shape.kind=kind
	layer.add_child(shape)
	return shape

func moon_hit(x:float,y:float,w:float,h:float,key:String,arg:Variant,enabled:bool=true)->Button:
	var b:=button("",x,y,w,h,key,arg,TEAL,enabled)
	for state in ["normal","disabled","pressed","hover","hover_pressed"]:b.add_theme_stylebox_override(state,StyleBoxEmpty.new())
	b.add_theme_stylebox_override("hover",skin(Color("ffefb716"),Color("ffe7a4ac"),18))
	return b

func moon_key(txt:String,x:float,w:float,key:String,enabled:bool,gold:bool=false)->Button:
	var bg:=Color("f8b62d") if gold else Color("225d88")
	var face:=gilt("key",x,889,w,113,bg if enabled else Color("303137"),BRASS if enabled else Color("777777"))
	face.lit=enabled
	var b:=moon_hit(x,889,w,113,key,0,enabled)
	b.add_theme_stylebox_override("hover",StyleBoxEmpty.new())
	b.text=txt
	b.add_theme_font_size_override("font_size",fit(HEAD,txt,45,w-(93 if w>310 else 57)))
	for style in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]:
		b.add_theme_color_override(style,Color("19191d") if gold else CREAM)
	b.add_theme_color_override("font_disabled_color",LILAC)
	b.mouse_entered.connect(func():face.hot=enabled;face.queue_redraw())
	b.mouse_exited.connect(func():face.hot=false;face.queue_redraw())
	b.button_down.connect(func():face.position.y=895)
	b.button_up.connect(func():face.position.y=889)
	return b

func moon_header()->void:
	pic("textures/logo",12,8,224,105)
	gilt("plate",36,116,191,49)
	var area:=Block.district(s.stage,s.goal)
	panel(36,168,191,35,SUN,INK,2,3)
	label(Block.PLACES[area],39,168,185,35,20,INK)
	label(t("stage").to_upper()+"   %02d"%s.stage,40,117,183,47,26,CREAM)
	if hall_image:tip(button("L",1657,32,63,61,"hall",0,VELVET,true,25),t("hall15"))
	tip(button("Ⅱ",1821,31,66,63,"pause",0,VELVET,true,31),t("pause"))
	tip(button("K",1738,32,65,61,"arsenal19",0,VELVET,true,25),t("arsenal19"))
	if s.route.type=="boss":
		var title:=t("book17")+"  D   ·   "+t("phase17")+" "+("II" if s.fight.second else "I")
		tip(button(title,1175,32,378,60,"book17",0,VELVET,true,25),t(s.route.art+"info"))
	if s.rule:
		var rule_text:=item("c"+str(s.rule),"desc")
		if s.rule==9:rule_text+="  "+t("h"+str(s.limit))
		if s.rule==8:rule_text+="  +"+str(s.shift)
		if s.muted:rule_text+="  "+item("r"+str(s.muted))
		gilt("plate",323,32,343,60)
		tip(label(item("c"+str(s.rule)),334,32,320,60,26,SUN),rule_text)
	if s.route.get("secret",""):
		var secret:String=s.route.secret
		var mark:=pic(secret,1567,29,69,69)
		mark.modulate=Color.WHITE if Run.E.unlocked(s) else LILAC
		tip(mark,t(secret+"hint")+"  "+t(secret+"info"))
	if s.contract>=0:
		var status: String="✓" if s.side.done else ("%d/%d"%Run.C.progress(s))
		gilt("plate",1141,31,392,61)
		tip(label(t("deal"+str(s.contract))+"   "+status,1154,31,365,61,23,SUN),t("bonus"+str(s.contract)))

func moon_foe(id:int,asset:String,name8:String,hit:Dictionary,hint:String)->void:
	var f:Dictionary=s.fight
	var team:bool=f.hp.size()>1
	var boss:bool=s.route.type=="boss"
	var focused:bool=f.pick==id
	var pos:=Hall.spot22(id,team,boss)
	var x:float=(245. if id==0 else 1315.) if team else (242. if boss else 324.)
	var hp:float=f.hp[id]
	var limit:float=f.maxhp[id]
	var plate:=gilt("plate",x,131,360,195,VELVET,BRASS if focused else Color("aaa69e"))
	if hp<=0.:plate.modulate.a=.65
	if team:
		var b:=moon_hit(x if id==0 else 968,118,707,243,"tactic",["target",id],hp>0)
		b.set_meta("target22",id)
		b.add_theme_stylebox_override("hover",StyleBoxEmpty.new())
		b.mouse_entered.connect(func():plate.hot=true;plate.queue_redraw())
		b.mouse_exited.connect(func():plate.hot=false;plate.queue_redraw())
		tip(b,t(s.route.art+"info"))
	var portrait:=pic(asset,pos.x-109,pos.y-111,218,222)
	portrait.visible=not hall_image and hp>0.
	portrait.modulate.a=1. if hp else .25
	portraits.append(portrait)
	if focused and hp>0.:
		var pointer:=gilt("target",pos.x,60)
		if not prefs.reduced and prefs.speed==0:
			var move:=pointer.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
			move.tween_property(pointer,"position:y",70.,.65)
			move.tween_property(pointer,"position:y",60.,.65)
	label(name8,x+43,140,302,51,34,CREAM)
	var text:=form(hp)+"  /  "+form(limit)
	if focused and f.block>0:text+="   "+(t("break8") if hit.pierce else "◆ "+form(hit.barrier))
	var reading:=label(text,x+29,189,302,40,27,CREAM)
	var now:=clampf(pow(10.,P.exponent(hp)-P.exponent(limit)),0.,1.) if hp else 0.
	var after:=clampf(pow(10.,P.exponent(hit.hp[id])-P.exponent(limit)),0.,now) if hit.hp[id] else 0.
	panel(x+48,233,265,23,Color("121215"))
	var bar:=panel(x+50,235,261*now,19,SUN)
	bar.visible=now>0.
	var predicted:=panel(x+50,235,261*after,19,Color("ff425c")) if after else null
	health_bars.append([reading,bar,limit,now,predicted])
	if team and hp:
		if id:
			hint=t("shield8")+"  +"+form(hit.block) if hit.block else t("none8")
			if hit.get("revived21",-1)==1:hint=t("raised21")+" +"+form(hit.heal)
		elif hit.get("interrupt21",false):hint=t("interrupt21")
		elif hit.tax:hint=t("thief")+"  −"+str(hit.tax)
		if hit.hp[id]<=0.:hint=t("fatal8")
	var info_label:=label(hint,x+32,263,296,49,26,MINT if id==0 else BLUE)
	if boss:tip(info_label,t(asset+"info"))
	emblem21(id,x-15,hit)

func moon_left()->void:
	var slots:=M.capacity(s)
	var step:=minf(125.,513./maxi(1,slots-1))
	for i in slots:
		var y:=228.+i*step
		var x:=33.+absf(i-2)*4.
		var live:bool=i<s.active.size()
		var rid:int=s.active[i] if live else 0
		var key:="r"+str(rid)
		var card:=gilt("card",x,y,144,153,Color("303137"),BRASS if live else Color("797976"))
		card.lit=live
		card.rotation=deg_to_rad(7.-i*2.)
		if not live:
			card.modulate.a=.75
			continue
		var image:=pic(key,x+15,y+4,103,minf(step-10.,109.))
		item_nodes[key]=image
		if rid==s.muted:image.modulate.a=.45
		var hit:=moon_hit(x,y,145,step,"relic",rid)
		hit.set_meta("rid",rid)
		tip(hit,info(key))
		if s.ranks.has(rid):label("III" if s.ranks[rid]==3 else "II",x+88,y+5,45,33,19,SUN)
	for i in s.reserve.size():
		var rid:int=s.reserve[i]
		var key:="r"+str(rid)
		var icon:=pic(key,17+60*i,921,57,57)
		item_nodes[key]=icon
		var hit:=moon_hit(17+60*i,921,57,57,"relic",rid)
		hit.set_meta("rid",rid)
		tip(hit,t("reserve")+"   ·   "+info(key))
	var gear:Array=s.get("elements22",[])
	for i in gear.size():
		tip(pic(gear[i],241+44*i,42,41,41),t(gear[i])+"  "+t(gear[i]+"info"))

func moon_right(hit:Dictionary)->void:
	var x:=1705.
	var y:=363. if s.route.type=="boss" else 266.
	gilt("plate",x,y,201,573,Color("19191df5"))
	for i in 2:
		var px:=x+15+i*88
		var flask:=gilt("vial",px,y+15,81,98,Color("f63d66") if not i else Color("459bd8"))
		flask.lit=i<s.uses.size()
		if flask.lit:
			var key:="u"+str(s.uses[i][0])
			item_nodes[key]=pic(key,px+19,y+60,43,43)
			var use:=moon_hit(px,y+17,84,100,"use",i)
			use.set_meta("use_index",i)
			tip(use,info(key))
		else:
			var bottle:=panel(px,y+17,84,100,Color.TRANSPARENT)
			flask.modulate.a=.46
			tip(bottle,t("uses")+"   "+str(s.uses.size())+"/2")
	panel(x+19,y+126,163,2,BRASS)
	var chips22:=gilt("chips",x+7,y+151,119,84)
	chips22.seed_id=s.chips
	if not s.chips:chips22.modulate.a=.3
	label(form(s.chips),x+124,y+153,65,77,32,CREAM)
	for i in 2:
		var top:=y+251+i*120
		panel(x+20,top,160,2,BRASS)
		var header22:=label(t("tries" if not i else "bolts"),x+11,top+9,179,50,26,CREAM)
		var amount:int=s.tries if not i else s.bolts
		if i and amount==2:
			header22.add_theme_color_override("font_color",RED)
			var danger:=panel(x+15,top+53,170,50,Color("d9434333"),RED,6)
			if not prefs.reduced and prefs.speed!=2 and prefs.flash:
				var pulse:=danger.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
				pulse.tween_property(danger,"modulate:a",.42,.42)
				pulse.tween_property(danger,"modulate:a",1.,.42)
		if i:
			tip(header22,t("burn"))
			if hit.cursed or hit.get("elements22",{}).get("dark",false) or hit.marks!=s.bolts:
				header22.text+="   → "+str(hit.marks)
				header22.add_theme_color_override("font_color",RED)
		if amount>3:label("× "+str(amount),x+19,top+54,163,53,35,SUN)
		else:
			for j in 3:
				var active:=j<amount
				var tone:=RED if i else SUN
				var dx:=x+35+j*50
				if active:panel(dx-5,top+58,40,40,Color(tone,.22),Color.TRANSPARENT,20)
				panel(dx,top+63,30,30,tone if active else VELVET,CREAM if active else BRASS,15)
				if active:panel(dx+7,top+68,11,9,CREAM)
	panel(x+20,y+488,160,2,BRASS)
	var meter:=label(form(s.bank)+" / "+form(s.target),x+14,y+499,173,54,22,CREAM)
	tip(meter,t("dam8")+"   /   "+t("target"))
