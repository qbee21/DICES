extends RefCounted

const Run=preload("res://scripts/core/run.gd")
const P=Run.P
const CAST:=["Big D","Uncle Ray","Smooth J","Auntie Mo","Lil Flex","Professor","DJ Double","Ace"]
const SHOUT:={"good":"NICE!","rare":"SHEEESH!","huge":"THAT'S CRAZY!","miss":"WHAT?!","first":"WHAT?!","second":"NO WAY!","loss":"BRUH!","risk":"ON FIRE!","passed":"NO WAY!","pricey":"BIG MONEY!","buy":"NICE!","broke":"OOPS!","victory":"LEGEND!","defeat":"BRUH!"}
const INK:=Color("19191d")
const PAPER:=Color("fff0d3")
const GOLD:=Color("ffc63b")
const HOT:=Color("ff6638")
var lines:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://resources/block_lines.json"))
var rng:=RandomNumberGenerator.new()
var recent:Dictionary={}
var next_line:=-1
var next_sound:=-1
var ending:=[]
var ending_key:=""

func pick(event:String)->Array:
	var options:Array=lines[event]
	var used:Array=recent.get(event,[])
	var i:=rng.randi_range(0,options.size()-1)
	while i in used:i=(i+1)%options.size()
	used.append(i)
	if used.size()>2:used.pop_front()
	recent[event]=used
	return options[i]

func outcome(ui,won:bool)->String:
	if not ui.prefs.get("reactions",true):return ""
	var event:="victory" if won else "defeat"
	var context:=event
	if won and ui.s.stats.busts==0 and ui.s.stats.rolls>0:
		context="clean"
	elif not won and ui.s.target>ui.s.bank and ui.s.bank>=P.mul(ui.s.target,.9):
		context="close"
	elif not won and ui.r and ui.r.last.get("event")=="bust":
		context="bust_out"
	if ending_key!=context:
		ending_key=context
		ending=pick(context)
	return "%s   %s — %s" % [SHOUT[event],CAST[int(ending[0])],ending[1+int(ui.prefs.lang)]]

func before(ui,action:String)->Dictionary:
	if ui.tutorial>=0 or ui.page!="round":return {}
	ending_key=""
	var reroll:bool=action!="bank" and ui.r.choosing()
	var passed:bool=reroll and ui.s.bank<ui.s.target and ui.r.forecast().bank>=ui.s.target
	var risk:bool=reroll and (ui.r.next_risk()>=2 or ui.s.bolts==2 or action=="hot")
	return {"bank":ui.s.bank,"bolts":ui.s.bolts,"passed":passed,"risk":risk}

func after(ui,note:Dictionary)->void:
	if not note:return
	var last:Dictionary=ui.r.last
	var event:String=last.get("event","")
	var hit:Dictionary=last.get("attack",{})
	var loss:float=hit.get("loss",0.)
	var bust:=event=="bust"
	if bust:loss=Run.Combat.minus(note.bank,ui.s.bank)
	var active:bool=ui.prefs.get("reactions",true)
	if loss>0 or (bust and note.bolts==2 and ui.s.bolts==0):
		ui.sounds.vinyl(active)
		var remaining:float=ui.s.bank if bust else P.add(hit.get("bank",ui.s.bank),hit.get("heal",0.))
		show_event(ui,"loss",loss,"",remaining)
		return
	if ui.s.bolts>note.bolts:
		show_event(ui,"second" if ui.s.bolts==2 else "first")
		return
	if ui.page!="round":return
	if bust or event=="rescue":
		show_event(ui,"miss")
		return
	var preview:Dictionary=last.get("preview",ui.r.preview)
	if not preview:return
	if preview.id==8:
		show_event(ui,"rare",0.,"LEGEND!")
	elif preview.mult>=50:
		show_event(ui,"huge")
	elif preview.id>=7:
		show_event(ui,"rare")
	elif note.passed:
		show_event(ui,"passed")
	elif note.risk:
		show_event(ui,"risk")
	elif preview.id>=3 and event!="bank":
		show_event(ui,"good",0.,"TOO EASY!" if preview.hot else "NICE!")

func purchase(ui,price:int)->void:
	show_event(ui,"pricey" if price>=8 else "buy",price)

func broke(ui)->void:
	show_event(ui,"broke")

class Balloon:
	extends Control
	var accent:Color
	var portrait:=false
	func _draw()->void:
		var w:=size.x
		var h:=size.y
		var left:=63 if portrait else 0
		var edge:=PackedVector2Array([Vector2(left+18,0),Vector2(w-14,0),Vector2(w,12),Vector2(w-6,h-12),Vector2(w-22,h),Vector2(left+9,h),Vector2(left,h-13),Vector2(left+7,68),Vector2(left-9,59),Vector2(left+8,49),Vector2(left+9,11)])
		var line:=edge.duplicate()
		line.append(edge[0])
		draw_colored_polygon(edge,PAPER)
		draw_polyline(line,INK,7,true)
		draw_colored_polygon(PackedVector2Array([Vector2(left+18,0),Vector2(w-14,0),Vector2(w-27,31),Vector2(left+11,31)]),accent)
		draw_polyline(line,INK,4,true)
		if portrait:
			draw_circle(Vector2(43,54),45,INK,true,-1,true)
			draw_circle(Vector2(43,54),41,accent,true,-1,true)
		for j in 3:
			draw_line(Vector2(w+1,19+j*10),Vector2(w+14,11+j*16),INK,4,true)

func show_event(ui,event:String,value:float=0.,shout:String="",remaining:float=0.)->void:
	var active:bool=ui.prefs.get("reactions",true)
	var penalty:=event=="loss"
	var bolt:=event in ["first","second"]
	var shop:=event in ["buy","pricey","broke"]
	if not active and not penalty and not bolt:return
	var now:=Time.get_ticks_msec()
	var talk:bool=active and now>=next_line and event!="buy"
	if not talk and not penalty and not bolt and event not in ["buy","pricey"]:return
	if talk:next_line=now+2650
	if active and event in ["huge","rare"] and now>=next_sound:
		ui.sounds.crowd()
		next_sound=now+4250
	var en:bool=ui.prefs.lang==1
	var line:=pick(event) if talk else []
	var width:=500 if shop else 449
	var balloon:=Balloon.new()
	var x:=666 if event=="broke" and ui.page=="offer" else (717 if shop else 670)
	var y:=848 if event=="broke" and ui.page=="offer" else (160 if shop else 16)
	var alert:=bolt or penalty or event in ["miss","broke"]
	balloon.portrait=talk
	balloon.accent=HOT if alert else GOLD
	ui.put(balloon,x,y,width,102)
	balloon.z_index=18
	if shop:
		for node in ui.layer.get_children():
			if node.has_meta("shop_line"):
				node.hide()
				balloon.tree_exiting.connect(node.show)
	balloon.pivot_offset=Vector2(45,76)
	var left:=93 if talk else 20
	var area:=width-left-29
	var title:String=(shout if shout else SHOUT[event]) if active else ""
	if talk:
		var actor:=int(line[0])
		var avatar:TextureRect=ui.pic("player"+str(actor),2,7,82,89)
		avatar.reparent(balloon,false)
		avatar.rotation=-.08 if alert else .06
		title+="   "+CAST[actor]
	var body:String=line[1+int(en)] if talk else ""
	if bolt:
		title+=("  BUST " if en else "  БОЛТ ")+("1/3" if event=="first" else "2/3")
		if not talk:body=("Next bolt costs points" if en else "Следующий болт снимет очки") if event=="second" else ("First bolt" if en else "Первый болт")
	elif penalty:
		title+=("   PENALTY" if en else "   ШТРАФ")
	elif event in ["buy","pricey"]:
		if value>0:title+="   −"+str(int(value))
		if not talk:body="Purchased" if en else "Куплено"
	var top:Label=ui.label(title,left,1,area,30,22,INK)
	top.reparent(balloon,false)
	var animate:bool=ui.duration()>0 and (shop or not ui.skip_animation)
	if penalty:
		var loss_text:="−"+P.fmt(value) if value else "0"
		var final:=P.fmt(remaining)
		var total:=P.add(remaining,value)
		var count:Label=ui.label(loss_text+"   /   "+P.fmt(total),left,30,area,41 if talk else 65,34,Color("a8271d"))
		count.reparent(balloon,false)
		count.text=loss_text+"   /   "+final
		if animate and value>0:
			count.create_tween().tween_method(func(t:float):
				count.text=loss_text+"   /   "+P.fmt(P.add(remaining,floor(P.mul(value,t)))),1.,0.,.32)
	if body:
		var caption:Label=ui.label(body,left,68 if penalty else 33,area,27 if penalty else 62,21 if penalty else 24,INK,1,false,not penalty)
		caption.reparent(balloon,false)
	var tw:=balloon.create_tween()
	if animate:
		tw.tween_property(balloon,"scale",Vector2.ONE,.16).from(Vector2.ONE*.74).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		if event=="second" or penalty:
			tw.tween_property(balloon,"rotation",0.,.26).from(-.035).set_trans(Tween.TRANS_ELASTIC)
	tw.tween_interval(2.15 if talk or penalty else 1.15)
	if animate:tw.tween_property(balloon,"modulate:a",0.,.12)
	tw.tween_callback(balloon.queue_free)
