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
	var main:=enabled and (gold or not r.choosing())
	var tone:=SUN if main else (Color("50505a") if enabled else Color("444348ad"))
	var face:=paint(x,877,w,143,tone)
	var b:=moon_hit(x+10,884,w-20,127,key,0,enabled)
	b.add_theme_stylebox_override("hover",StyleBoxEmpty.new())
	b.text=txt
	b.add_theme_font_override("font",chalk_font())
	b.add_theme_font_size_override("font_size",fit(chalk_font(),txt,67,w-85))
	for style in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]:
		b.add_theme_color_override(style,INK if main else CREAM)
	b.add_theme_color_override("font_disabled_color",Color("d4cfc5"))
	b.mouse_entered.connect(func():face.self_modulate=tone.lightened(.18) if enabled else tone)
	b.mouse_exited.connect(func():face.self_modulate=tone)
	b.button_down.connect(func():face.position.y=882)
	b.button_up.connect(func():face.position.y=877)
	return b

# A worn half-court line at the far edge of the asphalt, below the opponents.
class CourtArc extends Node2D:
	func _draw()->void:
		var tint:=Color("f7deaf")
		var last:=Vector2.ZERO
		for i in 321:
			var a:=PI*float(i)/320.
			var pt:=Vector2(960.-895.*cos(a),724.-356.*sin(a))
			if i:
				var grain:=sin(i*4.3)*sin(i*.67)
				draw_line(last,pt,Color(tint,.16+grain*.092),5.+grain*1.7,true)
			last=pt

func moon_header()->void:
	layer.add_child(CourtArc.new())
	var area:=Block.district(s.stage,s.goal)
	paint(15,9,292,84,Color("141318db"))
	var stage:=chalk(t("stage").to_upper()+"  %02d"%s.stage,34,11,245,65,46,SUN)
	stage.rotation=-.048
	tip(stage,Block.PLACES[area])
	paint(50,81,213,7,SUN).rotation=-.048
	paint(1577,9,336,83,Color("141318ef"))
	pic("chip",1616,13,74,68)
	chalk(form(s.chips),1690,15,99,62,43)
	if tutorial>=0:
		button(t("skip"),1280,15,262,68,"back")
		return
	paint(1794,23,5,45,CREAM)
	for x in [1830,1849]:panel(x,30,8,33,CREAM,Color.TRANSPARENT,2)
	tip(moon_hit(1806,12,72,67,"pause",0),t("pause"))
	if s.rule:
		var rule_text:=item("c"+str(s.rule),"desc")
		if s.rule==9:rule_text+="  "+t("h"+str(s.limit))
		if s.rule==8:rule_text+="  +"+str(s.shift)
		if s.muted:rule_text+="  "+item("r"+str(s.muted))
		paint(310,14,282,68,INK)
		tip(chalk(item("c"+str(s.rule)),326,14,250,68,29,SUN),rule_text)
	if s.route.get("secret",""):
		var secret:String=s.route.secret
		var mark:=pic(secret,1512,16,62,62)
		mark.modulate=Color.WHITE if Run.E.unlocked(s) else LILAC
		tip(mark,t(secret+"hint")+"  "+t(secret+"info"))
	if s.contract>=0:
		var status: String="✓" if s.side.done else ("%d/%d"%Run.C.progress(s))
		var x:=310 if not s.rule else 1314
		var width:=275 if x==310 else (191 if s.route.get("secret","") else 257)
		paint(x,12,width,72,INK)
		tip(chalk(t("deal"+str(s.contract))+"   "+status,x+11,15,width-22,65,26,SUN),t("bonus"+str(s.contract)))

func moon_foe(id:int,asset:String,name8:String,hit:Dictionary,hint:String)->void:
	var f:Dictionary=s.fight
	var team:bool=f.hp.size()>1
	var boss:bool=s.route.type=="boss"
	var focused:bool=f.pick==id
	var pos:=Hall.spot22(id,team,boss)
	var x:float=(245. if id==0 else 1315.) if team else (242. if boss else 415.)
	var hp:float=f.hp[id]
	var limit:float=f.maxhp[id]
	var compact:bool=team or boss or s.route.elite
	var surface:=paint(x-23,121 if compact else 140,404,217 if compact else 185,Color("141318d9"))
	if hp<=0.:surface.modulate.a=.65
	if team:
		var b:=moon_hit(x if id==0 else 968,118,707,243,"tactic",["target",id],hp>0)
		b.set_meta("target22",id)
		b.add_theme_stylebox_override("hover",StyleBoxEmpty.new())
		b.mouse_entered.connect(func():surface.modulate=Color(1.6,1.6,1.6))
		b.mouse_exited.connect(func():surface.modulate=Color.WHITE)
		tip(b,t(s.route.art+"info"))
	var portrait:=pic(asset,pos.x-109,pos.y-111,218,222)
	portrait.visible=not hall_image and hp>0.
	portrait.modulate.a=1. if hp else .25
	portraits.append(portrait)
	if boss and page=="round":
		var dossier:=moon_hit(pos.x-103,pos.y-100,206,205,"book17",0)
		tip(dossier,t("book17")+"   ·   "+boss_rule(asset))
	if team and focused and hp>0.:
		gilt("target",pos.x,116)
	chalk(name8,x+24,139 if compact else 152,312,64,43 if compact else 49,SUN if team and focused else CREAM)
	var text:=form(hp)+"  /  "+form(limit)
	if focused and hit.barrier>0:text+="   "+(t("break8") if hit.pierce else "◆ "+form(hit.barrier))
	var y:=208 if compact else 227
	var reading:=chalk(text,x+28,y+20,305,44,31)
	var now:=clampf(pow(10.,P.exponent(hp)-P.exponent(limit)),0.,1.) if hp else 0.
	var after:=clampf(pow(10.,P.exponent(hit.hp[id])-P.exponent(limit)),0.,now) if hit.hp[id] else 0.
	paint(x+44,y-3,273,20,Color("553039"))
	var bar:=panel(x+50,y,261*now,14,SUN)
	bar.visible=now>0.
	var predicted:=panel(x+50,y,261*after,14,Color("ed3948")) if after else null
	health_bars.append([reading,bar,limit,now,predicted])
	if team and hp:
		if id:
			hint=t("shield8")+"  +"+form(hit.block) if hit.block else t("none8")
			if hit.get("revived21",-1)==1:hint=t("raised21")+" +"+form(hit.heal)
		elif hit.get("interrupt21",false):hint=t("interrupt21")
		elif hit.tax:hint=t("thief")+"  −"+str(hit.tax)
		if hit.hp[id]<=0.:hint=t("fatal8")
	if compact or not hp or hit.hp[id]<=0. or hit.cracked:
		var info_label:=chalk(hint,x+22,271 if compact else 296,316,43,26,MINT if id==0 else BLUE)
		if boss:tip(info_label,boss_reply_help(asset))
	if tutorial<0:emblem21(id,x-30 if compact else 995.,hit)

const Radio=preload("res://scripts/ui/boombox.gd")
var radio:Radio

func moon_left()->void:
	var gear:Array=s.get("elements22",[])
	for i in gear.size():
		tip(pic(gear[i],24+57*i,349,55,55),t(gear[i])+"  "+t(gear[i]+"info"))
	var start:=411. if gear else 355.
	for reserve in [false,true]:
		var ids:Array=s.reserve if reserve else s.active
		var step:=minf(67. if reserve else 94.,(803.-start)/maxi(1,ids.size()))
		var x:=127. if reserve else 36.
		for i in ids.size():
			var rid:int=ids[i]
			var key:="r"+str(rid)
			var y:=start+i*step
			var icon:=pic(key,x,y,step-4.,step-4.)
			icon.rotation=-.11 if i%2 else .075
			item_nodes[key]=icon
			if reserve or rid==s.muted:icon.modulate.a=.60
			var hit:=moon_hit(x,y,step,step,"relic",rid)
			hit.set_meta("rid",rid)
			tip(hit,(t("reserve")+"   ·   " if reserve else "")+info(key))
			if s.ranks.has(rid):label("III" if s.ranks[rid]==3 else "II",x+step-22,y,34,25,17,SUN)

func moon_right(hit:Dictionary)->void:
	radio=Radio.new()
	layer.add_child(radio)
	radio.setup(self,hit)
	for i in s.uses.size():
		var key:="u"+str(s.uses[i][0])
		var x:float=1809.-i*87.
		item_nodes[key]=pic(key,x,366,80,80)
		var use:=moon_hit(x,366,80,80,"use",i)
		use.set_meta("use_index",i)
		tip(use,info(key))
