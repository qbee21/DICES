extends "res://scripts/ui/expansion.gd"

func burst(center:Vector2,color:Color,n:int,seconds:float,secondary:Color=CREAM)->void:
	if not prefs.particles or prefs.reduced or seconds<=0:return
	for i in n:
		var dot:=panel(center.x,center.y,randf_range(5,12),randf_range(10,25),color if i%2 else secondary,Color.TRANSPARENT,3)
		dot.z_index=20
		dot.rotation=randf_range(0,TAU)
		var dest:=center+Vector2.from_angle(i*2.4)*randf_range(66,184)
		var tw:=dot.create_tween()
		tw.tween_property(dot,"position",dest,seconds).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(dot,"rotation",dot.rotation+PI,seconds)
		tw.parallel().tween_property(dot,"modulate:a",0.0,seconds)
		tw.tween_callback(dot.queue_free)

func tally15(old_bank:float,power:float,duel:bool,heavy:bool,seconds:float)->void:
	var hand:Dictionary=r.last.preview
	var amount:float=r.last.score
	var accent:=SUN if heavy else MINT
	if not moon_table():panel(81,332,305,66,INK)
	var score:=label(form(old_bank),84,332,298,66,49,accent,0)
	if moon_table():score.hide()
	var count:=score.create_tween()
	count.tween_interval(seconds*.32)
	var update:=func(v:float):
		score.text=form(floor(v))
		score.add_theme_font_size_override("font_size",fit(HEAD,score.text,49,294))
	count.tween_method(update,old_bank,s.bank,seconds*.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	var caption:=t("thousand") if hand.id==8 and hand.resolved[0]==1 else t("h"+str(hand.id))
	if heavy and hand.id<7 and duel:caption=t("crush15")
	var formula:=form(hand.base)+" × "+form(hand.mult)+"   ›   "+form(hand.score)
	if power!=hand.score:formula+="   ›   "+form(power)
	var closeup:bool=duel and prefs.speed in [0,3]
	var moon:=moon_table()
	var width:=520 if moon and closeup else 666
	var left:=1160 if closeup else (627 if moon else 829)
	var ribbon:=panel(left,464 if closeup else 405,width,167,Color("18112ff8" if moon else "071f20f8"),accent,21,9)
	ribbon.name="Tally"
	ribbon.z_index=19
	ribbon.pivot_offset=ribbon.size*.5
	var title:=label(caption.to_upper(),17,8,width-34,39,28,accent)
	var detail:=label(formula,17,47,width-34,39,28,CREAM)
	var result:=label((t("dam8")+"  " if duel else "+")+form(amount),17,82,width-34,78,59,accent)
	for child in [title,detail,result]:child.reparent(ribbon,false)
	var enter:=ribbon.create_tween()
	enter.tween_property(ribbon,"scale",Vector2.ONE,seconds*.22).from(Vector2(.8,.8)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	result.pivot_offset=result.size*.5
	var pop:=result.create_tween().set_parallel()
	pop.tween_property(result,"modulate:a",1.,seconds*.10).from(0.).set_delay(seconds*.26)
	pop.tween_property(result,"scale",Vector2.ONE,seconds*.25).from(Vector2(.64,.64)).set_delay(seconds*.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if heavy and prefs.particles and not closeup:
		for side in [-1,1]:
			var center:=Vector2(left+333+side*332,488)
			for i in 7:
				var ray:=panel(center.x,center.y,86 if i%2 else 54,9,accent,Color.TRANSPARENT,4)
				ray.z_index=18
				ray.rotation=(i-3)*.35+(PI if side<0 else 0.)
				var fx:=ray.create_tween().set_parallel()
				fx.tween_property(ray,"position",center+Vector2.from_angle(ray.rotation)*153,seconds*.6).set_delay(seconds*.29).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
				fx.tween_property(ray,"modulate:a",0.,seconds*.48).set_delay(seconds*.52)
				ray.hide()
				fx.tween_callback(ray.show).set_delay(seconds*.29)

func bank_fx(p:Dictionary,seconds:float)->void:
	var focus:=Vector2(960,908) if moon_table() else Vector2(235,367)
	var stamp:=0
	for i in die_nodes.size():
		if not p.mask&(1<<i):continue
		var die:Control=die_nodes[i]
		var at:=die.position
		var amount:float=p.pips[i]
		var chip:=label("+"+form(amount),at.x-10,at.y+22,184,68,34,SUN)
		chip.add_theme_stylebox_override("normal",skin(INK,MINT,14,4))
		chip.pivot_offset=chip.size/2
		chip.z_index=16
		var tw:=chip.create_tween()
		var delay:=seconds*0.055*stamp
		tw.tween_property(chip,"position:y",at.y-53,seconds*0.26).set_delay(delay)
		tw.tween_property(chip,"position",focus-chip.size/2,seconds*0.48).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(chip,"scale",Vector2(0.28,0.28),seconds*0.48)
		tw.parallel().tween_property(chip,"modulate:a",0.0,seconds*0.48)
		stamp+=1
	var seen:={}
	for e in p.log:
		var name:String=e[0]
		if not item_nodes.has(name) or name in seen:continue
		var n:TextureRect=item_nodes[name]
		var delay:=minf(0.50,seen.size()*0.10)*seconds
		seen[name]=true
		var bounce:=n.create_tween()
		bounce.tween_property(n,"scale",Vector2(1.26,1.26),seconds*0.21).set_delay(delay)
		bounce.parallel().tween_property(n,"position:y",n.position.y-14,seconds*0.21).set_delay(delay)
		bounce.tween_property(n,"scale",Vector2.ONE,seconds*0.25)
		bounce.parallel().tween_property(n,"position:y",n.position.y,seconds*0.25)
		if prefs.flash:bounce.parallel().tween_property(n,"modulate",SUN,seconds*0.15)
		var pop:=label(("+" if e[1]<2 else "×")+form(e[2]),n.position.x-8,110,92,41,23,SUN)
		pop.z_index=22
		pop.add_theme_stylebox_override("normal",skin(INK,TEAL,10))
		pop.modulate.a=0
		pop.create_tween().tween_property(pop,"modulate:a",1.0,seconds*0.15).set_delay(delay)
		if int(name.substr(1))>=45:burst(n.position+n.size/2,SUN,8,seconds)

func shatter(seconds:float)->void:
	if seconds<=0 or prefs.reduced:return
	for node in die_nodes:
		node.hide()
		for j in 4:
			var piece:=TextureRect.new()
			var atlas:=AtlasTexture.new()
			atlas.atlas=node.texture
			var size:Vector2=atlas.atlas.get_size()/2
			var dir:=Vector2(j%2,int(j/2.0))
			atlas.region=Rect2(dir*size,size)
			piece.texture=atlas
			piece.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
			var start:Vector2=node.position+dir*84.5
			put(piece,start.x,start.y,84.5,84.5)
			piece.scale=node.scale
			piece.pivot_offset=Vector2(42,42)
			var tw:=piece.create_tween()
			tw.tween_property(piece,"position",start+(dir-Vector2(0.5,0.5))*112+Vector2(0,42),seconds)
			tw.parallel().tween_property(piece,"rotation",(dir.x-0.5)*1.3,seconds)
			tw.parallel().tween_property(piece,"modulate:a",0.0,seconds)

func land(seconds:float)->void:
	if seconds<=0 or not r.choosing():return
	for i in die_nodes.size():
		if tray_image or s.locked & (1<<i):continue
		var die:TextureRect=die_nodes[i]
		var tw:=die.create_tween()
		tw.tween_property(die,"scale",die.scale,seconds*0.44).from(die.scale*Vector2(1.07,0.9)).set_trans(Tween.TRANS_BACK)
	if r.last.get("event")=="rescue":return
	var hands:=S.reveal_hands(s,r.preview)
	if not hands:return
	var reveal:=HandReveal.new()
	reveal.name="HandReveal"
	layer.add_child(reveal)
	# Keep die numbers, lock badges and enemy marks above the outline.
	layer.move_child(reveal,ornaments[0][0].get_index())
	reveal.start(self,hands)
	if r.preview.id==8 and r.preview.resolved[0]==1:
		burst(Vector2(1130,400),HandReveal.PINK,46,reveal.seconds,HandReveal.CYAN)

const HandReveal=preload("res://scripts/ui/hand_reveal.gd")

func skip_reveal()->bool:
	var reveal:=layer.get_node_or_null("HandReveal") as HandReveal
	if not reveal or reveal.is_queued_for_deletion():return false
	reveal.cancel()
	return true

func celebrate_link(key:String,seconds:float)->void:
	if seconds<=0:return
	var image:=pic(key,807,289,306,306)
	image.z_index=44
	burst(Vector2(960,446),SUN,31,seconds*1.6)
	var tw:=image.create_tween()
	tw.tween_property(image,"scale",Vector2.ONE,seconds*0.56).from(Vector2(.24,.24)).set_trans(Tween.TRANS_BACK)
	tw.tween_property(image,"modulate:a",0.0,seconds).set_delay(seconds*0.58)
	tw.tween_callback(image.queue_free)
