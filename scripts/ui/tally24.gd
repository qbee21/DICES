extends Panel

# Everything on this track is read from the committed hand. The clock only
# drives the display. Cancelling it cannot apply an effect a second time.
const P=preload("res://scripts/core/numbers.gd")
const Reveal=preload("res://scripts/ui/hand_reveal.gd")
const GOLD=Color("f8b62d")
const IVORY=Color("f5e9ce")
const INK=Color("19191d")
const MINT=Color("72d6a5")
var mask:int
var amount:float
var lead:float
var strength:float
var relics:Array[String]=[]
var points:Array[Vector2]=[]
var contact:float
var counter:Label
var progress:=0.
var accent:Color
var particles:bool
var flashes:bool
var elapsed:=0.

static func triggers(entries:Array)->Array[String]:
	var result:Array[String]=[]
	for entry in entries:
		var key:String=entry[0]
		if not key.begins_with("r") or not key.substr(1).is_valid_int() or key in result:continue
		if entry[2]==(0 if entry[1]<2 else 1):continue
		result.append(key)
	return result

func start(ui,power:float,duel:bool,heavy:bool,seconds:float)->void:
	name="Tally"
	var hand:Dictionary=ui.r.last.preview
	amount=ui.r.last.attack.net
	mask=hand.mask
	particles=ui.prefs.particles
	flashes=ui.prefs.flash
	var mode:int=ui.prefs.speed
	var moon:bool=ui.moon_table()
	var closeup:=duel and mode in [0,3]
	accent=GOLD if heavy else MINT
	# Compare in log space so very large encoded scores keep the same scale.
	strength=clampf(1.+.38*(P.exponent(amount)-P.exponent(maxf(1.,ui.s.target))),0.,1.) if amount>0. else 0.
	relics=triggers(hand.log)
	if mode==3:lead=.38+.17*mini(8,relics.size())
	elif mode==0 and relics:lead=.12+.105*mini(6,relics.size())
	contact=lead+seconds*.32
	for i in ui.toss.centers.size():
		if mask&(1<<i):points.append(ui.toss.centers[i])
	if moon:ui.put(self,314,362,1292,86)
	else:ui.put(self,1160 if closeup else 829,454 if closeup else 400,666,182)
	z_index=19
	pivot_offset=size*.5
	add_theme_stylebox_override("panel",ui.skin(Color("19191dfa"),accent,6,8))
	var card:=Reveal.caption(ui,hand)
	var formula:=P.fmt(hand.base)+" × "+P.fmt(hand.mult)+"   ›   "+P.fmt(hand.score)
	if power!=hand.score:formula+="   ›   "+P.fmt(power)
	if ui.r.last.get("wager26",false):formula+="   ×2"
	if ui.r.last.attack.loss>0.:formula+="   −"+P.fmt(ui.r.last.attack.loss)
	var prefix:String=ui.t("dam8")+"  " if duel else "+"
	var title:Label
	var detail:Label
	if moon:
		title=ui.label(card.title,20,3,342,68,35,accent)
		detail=ui.label(formula,374,3,430,68,30,IVORY)
		counter=ui.label(prefix+P.fmt(amount),841,3,420,68,45,GOLD)
	else:
		title=ui.label(card.title,16,6,634,44,32,accent)
		detail=ui.label(formula,16,51,634,38,27,IVORY)
		counter=ui.label(prefix+P.fmt(amount),16,87,634,82,57,GOLD)
	counter.pivot_offset=counter.size*.5
	for child in [title,detail,counter]:child.reparent(self,false)
	var clock:=create_tween().set_parallel()
	clock.tween_property(self,"scale",Vector2.ONE,minf(.18,contact*.8)).from(Vector2(.78,.78)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var base:String=P.fmt(hand.base)
	var count:=func(t:float):
		progress=t
		if mode in [0,3] and hand.mult>1. and t<.58:
			var growing:=maxf(1.,P.mul(hand.mult,t/.58))
			detail.text=base+" × "+P.fmt(floorf(growing))
		else:detail.text=formula
		counter.text=prefix+P.fmt(amount if t>=1. else floor(P.mul(amount,t)))
		queue_redraw()
	count.call(0.)
	clock.tween_method(count,0.,1.,contact).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	clock.tween_property(counter,"scale",Vector2.ONE,seconds*.27).from(Vector2.ONE*(1.06+.10*strength)).set_delay(contact).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	ui.sounds.cue24("combo",0,strength)
	if mode!=1:
		for i in relics.size():
			var delay:=lead*(i+.48)/relics.size()
			pulse(ui,relics[i],delay,hand.log)
			clock.tween_callback(ui.sounds.cue24.bind("relic",i,strength)).set_delay(delay)
		if heavy or lead>.25:
			clock.tween_callback(ui.sounds.cue24.bind("charge",0,strength)).set_delay(maxf(0.,contact-.23))
	if not duel:
		clock.tween_callback(ui.sounds.cue24.bind("slam",0,strength)).set_delay(contact)

func pulse(ui,key:String,delay:float,entries:Array)->void:
	var icon:TextureRect=ui.item_nodes.get(key)
	if not is_instance_valid(icon):return
	var center:=icon.get_rect().get_center()
	var badge:Panel=ui.panel(center.x-63,center.y-58,126,116,Color("19191df8"),GOLD,5,4)
	badge.z_index=21
	badge.pivot_offset=badge.size*.5
	var art:TextureRect=ui.pic(key,12,7,102,102)
	art.reparent(badge,false)
	var parts:=PackedStringArray()
	for e in entries:
		if e[0]!=key or e[2]==(0 if e[1]<2 else 1):continue
		var number:=P.fmt(e[2])
		parts.append(["+"+number,"+"+number+" ×","×"+number,"×"+number][e[1]])
	var text:Label=ui.label("  ".join(parts),118 if center.x<1560 else -147,33,155,50,29,GOLD)
	text.add_theme_stylebox_override("normal",ui.skin(INK,GOLD,4))
	text.reparent(badge,false)
	badge.hide()
	var tw:=badge.create_tween()
	tw.tween_interval(delay)
	tw.tween_callback(badge.show)
	tw.tween_property(badge,"scale",Vector2.ONE,.09).from(Vector2(.72,.72)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(.11)
	tw.tween_property(badge,"modulate:a",0.,.18)
	tw.parallel().tween_property(badge,"position:y",badge.position.y-17.,.18)
	tw.tween_callback(badge.queue_free)

func launch_number(ui,goal:Vector2,seconds:float)->void:
	if not particles or amount<=0. or ui.prefs.speed==1:return
	var start:=position+counter.get_rect().get_center()
	var number:Label=ui.label(P.fmt(amount),0,0,380,99,68,GOLD)
	number.add_theme_color_override("font_outline_color",INK)
	number.add_theme_constant_override("outline_size",13)
	number.pivot_offset=number.size*.5
	number.z_index=26
	number.hide()
	var flight:=seconds*.23
	var move:=func(t:float):
		number.position=start.lerp(goal,t*t)+Vector2.UP*sin(PI*t)*67.-number.pivot_offset
		number.scale=Vector2.ONE*(.45+t*(.55+.18*strength))
	var tw:=number.create_tween()
	tw.tween_interval(contact-flight)
	tw.tween_callback(number.show)
	tw.tween_method(move,0.,1.,flight)
	tw.tween_property(number,"position:y",goal.y-number.pivot_offset.y-102.,seconds*.31).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(number,"modulate:a",0.,seconds*.31)
	tw.tween_callback(number.queue_free)

func _process(delta:float)->void:
	elapsed+=delta
	if elapsed>contact:
		set_process(false)
	queue_redraw()

func _draw()->void:
	var step:=size.x*.90/16.
	for i in 16:
		var tick:=Vector2(size.x*.05+step*i,size.y-10.)
		var tone:=GOLD if i<progress*16. else Color("524f54")
		draw_line(tick,tick+Vector2(step-6.,0.),tone,6.)
	if elapsed>=contact:return
	var t:=elapsed/contact
	var pulse:=sin(PI*t)
	var local:=get_transform().affine_inverse()
	for point in points:
		var at:Vector2=local*point
		for side in [-1,1]:
			var x:float=side*(88.+(7.*pulse if flashes else 0.))
			var origin:=at+Vector2(x,-7.)
			var tip:=origin+Vector2(side*17.,-19.)
			var end:=tip+Vector2(0.,38.)
			var path:=PackedVector2Array([tip,origin,end])
			draw_polyline(path,Color(INK,pulse),12.,true)
			draw_polyline(path,Color(GOLD,pulse),6.,true)
