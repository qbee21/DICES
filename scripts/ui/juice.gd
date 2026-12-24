extends "res://scripts/ui/expansion.gd"

func burst(center:Vector2,color:Color,n:int,seconds:float,secondary:Color=CREAM)->void:
	if not prefs.particles or prefs.reduced or prefs.speed==2 or seconds<=0:return
	for i in n:
		var dot:=panel(center.x,center.y,randf_range(5,12),randf_range(10,25),color if i%2 else secondary,INK,1)
		dot.z_index=20
		dot.rotation=randf_range(0,TAU)
		var dest:=center+Vector2.from_angle(i*2.4)*randf_range(66,184)
		var tw:=dot.create_tween()
		tw.tween_property(dot,"position",dest,seconds).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(dot,"rotation",dot.rotation+PI,seconds)
		tw.parallel().tween_property(dot,"modulate:a",0.0,seconds)
		tw.tween_callback(dot.queue_free)

const Tally24=preload("res://scripts/ui/tally24.gd")

func bank_fx(p:Dictionary,seconds:float,tally:Tally24,old_bank:float)->void:
	if not moon_table():
		panel(81,332,305,66,INK)
		var score:=label(form(old_bank),84,332,298,66,49,tally.accent,0)
		var count:=score.create_tween()
		count.tween_interval(tally.contact)
		var update:=func(v:float):
			score.text=form(floor(v))
			score.add_theme_font_size_override("font_size",fit(HEAD,score.text,49,294))
		count.tween_method(update,old_bank,s.bank,seconds*.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	var focus:=tally.position+tally.size*.5
	var stamp:=0
	for i in die_nodes.size():
		if not p.mask&(1<<i):continue
		var die:Control=die_nodes[i]
		var at:=die.position
		var amount:float=p.pips[i]
		var ceiling:=455. if moon_table() else 0.
		var chip:=label("+"+form(amount),at.x+13,maxf(at.y-42,ceiling),143,54,30,SUN)
		chip.add_theme_stylebox_override("normal",skin(INK,SUN,4,4))
		chip.pivot_offset=chip.size/2
		chip.z_index=16
		var tw:=chip.create_tween()
		var delay:=(seconds+tally.lead)*0.035*stamp
		tw.tween_property(chip,"position:y",maxf(at.y-79,ceiling),tally.contact*.4).set_delay(delay)
		tw.tween_property(chip,"position",focus-chip.size/2,tally.contact*.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(chip,"scale",Vector2(0.28,0.28),tally.contact*.6)
		tw.parallel().tween_property(chip,"modulate:a",0.0,tally.contact*.6)
		stamp+=1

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
	if seconds<=0 or prefs.reduced or prefs.speed==2 or not r.choosing():return
	if r.last.get("event")=="rescue" or r.preview.get("id",-1)<0:return
	var rare:bool=r.preview.id>=7
	if tray_image:
		tray.emphasize(r.preview.mask,rare,seconds)
	else:
		for i in die_nodes.size():
			if not r.preview.mask&(1<<i):continue
			var die:TextureRect=die_nodes[i]
			var tw:=die.create_tween()
			var peak:=die.scale*(1.13 if rare else 1.08)
			tw.tween_property(die,"scale",peak,.065).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			tw.tween_property(die,"scale",die.scale,.13).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var reveal:=HandReveal.new()
	reveal.name="HandReveal"
	layer.add_child(reveal)
	# Keep die numbers, lock badges and enemy marks above the outline.
	layer.move_child(reveal,ornaments[0][0].get_index())
	reveal.start(self,r.preview)
	if r.preview.id==8 and r.preview.resolved[0]==1:
		burst(reveal.center_ui,HandReveal.GOLD,46,reveal.seconds,HandReveal.CYAN)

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
