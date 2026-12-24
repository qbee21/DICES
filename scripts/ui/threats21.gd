extends "res://scripts/ui/atlas.gd"

const Intent=Run.Combat.Intents
const GLYPHS21={"freeze21":"ice17","poison21":"poison21","snatch21":"chip","fury21":"fire14",
	"revive21":"r68","raid21":"chip","copy21":"boss4","medics":"medic","sappers":"fuse"}
const ACID21=Color("b8f978")

func marks21(hit:Dictionary)->String:
	var out:=" №"+str(hit.marked+1)
	if hit.has("extra21"):out+=" + №"+str(hit.extra21+1)
	return out

func emblem21(id:int,x:float,hit:Dictionary)->void:
	if s.tries<=1 or s.fight.hp[id]<=0 or hit.hp.max()<=0:return
	var art:String=s.route.art
	var action:String=hit.get("intent21","")
	var stopped:bool=hit.get("interrupt21",false)
	var icon:String=GLYPHS21.get(action,"")
	if id==1:
		icon="u8"
		stopped=not hit.block
	elif not icon:
		if art=="medics" or art=="sappers":
			icon=GLYPHS21[art]
			stopped=hit.hp[id]<=0 or (art=="sappers" and s.fight.turn%2==0)
		elif s.route.elite and s.route.has("affix21"):
			icon=AFFIX_ICONS21[s.route.affix21]
			stopped=not hit.block and not hit.tax and not hit.effect and not hit.has("revived21") and s.route.affix21!="immortal21"
		elif hit.effect:icon=hit.effect
		elif hit.block:icon="u8"
		elif hit.tax:icon="chip"
		else:return
	var tone:=MINT if stopped else (BLUE if icon=="ice17" else (ACID21 if icon=="poison21" else SUN))
	var stamp:=panel(x+3,164,50,50,INK,tone,24,3)
	if moon_table() and s.route.type=="fight":
		stamp.position.y=200
		stamp.scale=Vector2.ONE*1.52
	stamp.set_meta("intent21",action)
	stamp.set_meta("stopped21",stopped)
	stamp.pivot_offset=Vector2(25,25)
	stamp.z_index=4
	var image:=pic(icon,7,7,36,36)
	image.reparent(stamp,false)
	if stopped:
		image.modulate.a=.46
		var bar:=panel(0,22,50,7,MINT,Color.TRANSPARENT,3)
		bar.pivot_offset=Vector2(25,3)
		bar.rotation=-.79
		bar.reparent(stamp,false)
	elif not moon_table() and not prefs.reduced and prefs.speed not in [1,2]:
		var pulse:=stamp.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
		pulse.tween_property(stamp,"scale",Vector2.ONE*1.12,.52)
		pulse.tween_property(stamp,"scale",Vector2.ONE,.52)

func solo21(hit:Dictionary,w:float)->void:
	var art:String=s.route.art
	var move:String=hit.get("intent21","")
	var countered:bool=hit.get("interrupt21",false)
	var title:=t("pure21")
	var line:=""
	var shade:=MINT
	if hit.hp[0]<=0:title=t("fatal8")
	elif s.tries<=1:title=t("lastStand21")
	elif move:
		title=t(move)
		shade=SUN
		match move:
			"freeze21":
				shade=BLUE
				if hit.effect:title+=marks21(hit)
				line=t("iceGoal21")
			"poison21":
				shade=ACID21
				if hit.effect:title+=marks21(hit)+"    −25%"
				line=t("poisonGoal21")
			"fury21":
				if hit.block:title+="    "+t("shield8")+" +"+form(hit.block)
				line=t("rageGoal21")%form(Intent.threshold(s))
			"raid21":
				if hit.tax:title+="    −1 "+t("steal8")
				line=t("raidGoal21")
		if countered:
			shade=MINT
			title="✓    "+t("interrupt21")+"    ·    "+title
	if hit.get("loss",0.)>0:line+="   /   "+t("curse8")+" −"+form(hit.loss)
	var heading:Label
	if moon_table():
		heading=chalk(title,1088,155 if line else 193,w-48,80,54,shade,0)
		heading.rotation=-.025
	else:heading=label(title,959,185 if line else 206,w-15,59,34,shade,0)
	heading.set_meta("threat21",move)
	tip(heading,t(art+"info"))
	if line:
		if moon_table():
			var note:=chalk(line,1088,231,w-48,66,40,Color("afe0fb"),0)
			note.rotation=-.025
			var width:=chalk_font().get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,note.get_theme_font_size("font_size")).x
			paint(1091,302,minf(width,w-48),6,Color("99d1f2")).rotation=-.025
		else:label(line,959,244,w-15,65,26,CREAM,0,true,true)

func choreograph21(fx,hit:Dictionary)->void:
	if fx.actors.is_empty() or fx.actors[0].dead:return
	var a:Dictionary=fx.actors[0]
	if hit.get("interrupt21",false):
		a.action="interrupt21"
		a.color=MINT
		fx.text_color=MINT
		return
	match hit.get("move21",""):
		"freeze21":a.action="freeze21"
		"fury21":
			a.action="rage21"
			a.color=RED
		"revive21":a.action="revive21"
		"poison21":
			a.action="poison21"
			a.color=ACID21
			fx.text_color=ACID21
