extends "res://scripts/ui/canvas.gd"

var detour_lane19:=-1
var detour_stage19:=-1

func toggle_detour19()->void:
	if page!="map" or s.phase!="map" or view_stage!=s.stage or not R.accessible(s,view_lane):return
	var node:Dictionary=s.map[view_stage-1][view_lane]
	if not node.has("detour19"):return
	detour_lane19=-1 if detour_stage19==view_stage and detour_lane19==view_lane else view_lane
	detour_stage19=view_stage
	dispatch("select_node",[view_stage-1,view_lane])

func apply_detour19()->void:
	if detour_stage19==s.stage and detour_lane19==s.route.lane:Run.Rooms.detour19(s)
	detour_lane19=-1

var view_stage:=0
var alt_stage:=-1
var hidden_stage:=-1
var hidden_id:=""
var guide_id:=""
var view_lane:=0
const ATLAS_COLORS={"fight":MINT,"pack":BLUE,"elite":RED,"cache":SUN,"boss":Color("d4afff")}
const Sheet=preload("res://scripts/ui/route_sheet.gd")
const RouteArt=preload("res://assets/textures/route22.png")
const AFFIX_ICONS21={"armor21":"u8","greed21":"chip","rage21":"fire14","curse21":"hex17","immortal21":"r68"}

func atlas_limit()->int:
	return s.map.size() if s.endless else s.goal

func atlas_first()->int:
	return 1+int((view_stage-1)/5.0)*5

func available()->Array:
	if s.phase!="map":return [s.route.lane]
	var a:=[]
	for i in s.map[s.stage-1].size():
		if R.accessible(s,i):a.append(i)
	return a

func navigate(code:int)->void:
	var choices:=available()
	if code in [KEY_ENTER,KEY_KP_ENTER]:
		if view_stage==s.stage and view_lane in choices:dispatch("node",view_lane)
		else:dispatch("atlas_home")
		return
	if code>=KEY_1 and code<=KEY_4:
		if code-KEY_1 in choices:dispatch("select_node",[s.stage-1,code-KEY_1])
		return
	if code in [KEY_LEFT,KEY_RIGHT]:
		view_stage=clampi(view_stage+(1 if code==KEY_RIGHT else -1),s.stage,atlas_limit())
		view_lane=mini(view_lane,s.map[view_stage-1].size()-1)
		if view_stage==s.stage and not view_lane in choices:view_lane=choices.front()
	else:
		var ids:Array=choices if view_stage==s.stage else range(s.map[view_stage-1].size())
		view_lane=ids[posmod(ids.find(view_lane)+(1 if code==KEY_DOWN else -1),ids.size())]
	dispatch("select_node",[view_stage-1,view_lane])

func point8(stage:int,i:int)->Vector2:
	var n:int=s.map[stage-1].size()
	var gap:=minf(325,997.0/maxi(1,mini(4,atlas_limit()-atlas_first())))
	var mid:=minf(4,atlas_limit()-atlas_first())*0.5
	return Vector2(681+(stage-atlas_first()-mid)*gap,518+(i-(n-1)*0.5)*137)

func arrow(a:Vector2,b:Vector2,col:Color,lit:bool)->void:
	var v:=b-a
	var unit:=v.normalized()
	var inset:=minf(76/absf(unit.x),57/maxf(0.001,absf(unit.y)))
	var start:=a+unit*inset
	var finish:=b-unit*(inset+6)
	if not lit:
		var dots:=Node2D.new()
		layer.add_child(dots)
		var count:=maxi(2,roundi(start.distance_to(finish)/14.))
		dots.draw.connect(func():
			for i in count:
				dots.draw_circle(start.lerp(finish,(i+.5)/count),3.7,col,true,-1,true))
		return
	for thickness in [17,7]:
		var line:=Line2D.new()
		line.points=PackedVector2Array([start,finish-unit*9])
		line.width=thickness
		line.default_color=Color(col,.18) if thickness>7 else col
		line.antialiased=true
		layer.add_child(line)
	var triangle:=Polygon2D.new()
	var base:=finish-unit*18
	var w:=unit.orthogonal()*11
	triangle.polygon=PackedVector2Array([finish,base+w,base-w])
	triangle.color=col
	layer.add_child(triangle)

func road_graph(first:int,last:int,open:Array)->Dictionary:
	var reach:={}
	reach[s.stage]=open
	for depth in range(s.stage,last):
		var next:=[]
		for i in reach[depth]:
			for dest in s.map[depth-1][i].exits:
				if not dest in next:next.append(dest)
		reach[depth+1]=next
	for depth in range(first,last):
		var row:Array=s.map[depth-1]
		for i in row.size():
			for dest in row[i].exits:
				var active:bool=depth==view_stage and i==view_lane and i in reach.get(depth,[])
				var walked:bool=depth<=s.trail.size() and s.trail[depth-1]==i and (depth==s.trail.size() or s.trail[depth]==dest)
				var viable:bool=i in reach.get(depth,[])
				var col:=SUN if active else (MINT if walked else (Color("d399e6") if viable else Color("704577")))
				arrow(point8(depth,i),point8(depth+1,dest),col,active or walked)
	return reach

func route_portrait(art:String,center:Vector2,side:float)->TextureRect:
	var index_in_sheet:=Sheet.IDS.find(art)
	var origin:=center-Vector2.ONE*side*.5
	if index_in_sheet<0:return pic(art,origin.x,origin.y,side,side)
	var n:=TextureRect.new()
	n.texture=sheet_icon(RouteArt,Sheet.cell(index_in_sheet),Sheet.SIDE)
	n.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	n.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	put(n,origin.x,origin.y,side,side)
	return n

func show_map()->void:
	var playable:bool=s.phase=="map"
	var open:=available()
	if view_stage<s.stage or view_stage>atlas_limit() or view_lane>=s.map[view_stage-1].size():
		view_stage=s.stage
		view_lane=open.front()
	var first:=atlas_first()
	var last:=mini(first+4,atlas_limit())
	var row:Array=s.map[view_stage-1]
	var node:Dictionary=row[view_lane]
	var boss:bool=node.type=="boss"
	if boss:node=gate_node()
	var col:Color=ATLAS_COLORS[node.type]
	var free:bool=node.type=="cache"
	header(t("atlas")+"    /    "+t("chapter")+" "+str(1+int((first-1)/5.0)),false,false,705)
	trophy_button(1101,42)
	chips(1408,42)
	button("II",1650,40,90,64,"pause")
	button("×" if playable else "‹",1760,40,90,64,"saves" if playable else "back")
	panel(53,141,1257,690,Color("17092942"),RIM,28,9)
	panel(62,148,1238,63,DIM)
	label(t("stage")+"   %02d"%s.stage+"  /  "+("∞" if s.endless else str(s.goal)),88,151,344,62,32,CREAM,0)
	label(t("pathkey"),442,151,559,62,23,LOW,2,true)
	button("‹",1042,156,78,46,"select_node",[first-6,0],TEAL,first>s.stage)
	button("›",1132,156,78,46,"select_node",[last,0],TEAL,last<atlas_limit())
	tip(button("◎",1222,156,58,46,"atlas_home",0,SUN),t("here")+"\nSEED   "+s.key)
	var reach:=road_graph(first,last,open)
	for st in range(first,last+1):
		var x:=point8(st,0).x
		var stage_color:=MINT if st==s.stage else LOW
		var cap:=180 if st==s.stage else 82
		panel(x-cap*.5,218,cap,39,INK,MINT if st==s.stage else RIM,13)
		label((t("where")+"  " if st==s.stage else "")+"%02d"%st,x-cap*.5+5,218,cap-10,39,22,stage_color)
		for j in s.map[st-1].size():
			var entry:Dictionary=s.map[st-1][j]
			var pt:=point8(st,j)
			var live:bool=st==s.stage and j in open
			var viable:bool=j in reach.get(st,[])
			var chosen:bool=st==view_stage and j==view_lane
			var passed:bool=st<=s.trail.size() and s.trail[st-1]==j
			var tint:Color=ATLAS_COLORS[entry.type]
			var hit:=button("",pt.x-75,pt.y-58,150,116,"select_node",[st-1,j],TEAL,st>=s.stage)
			var border:=SUN if chosen else (MINT if live or passed else (RIM if viable else TEAL))
			for state in ["normal","disabled"]:hit.add_theme_stylebox_override(state,StyleBoxEmpty.new())
			hit.add_theme_stylebox_override("hover",skin(Color("ffecb917"),Color("ffde8680"),21))
			var plinth:=preload("res://scripts/ui/gilt22.gd").new()
			plinth.kind="pedestal"
			plinth.position=pt+Vector2(-68,4)
			plinth.extent=Vector2(136,31)
			plinth.trim=border
			plinth.lit=chosen
			layer.add_child(plinth)
			var art:String=s.stats.hidden.get(st,s.stats.rivals.get(st,entry.art))
			if chosen:art=node.art
			var side:=124 if entry.type=="boss" else (104 if entry.type=="pack" else 85)
			var img:=route_portrait(art,pt+Vector2(0,21-side*.5),side)
			if not viable and not passed and not chosen:img.modulate.a=.26
			panel(pt.x-66,pt.y+23,132,34,INK,border,11)
			var badge:String=entry.get("affix21","")
			if badge:
				pic(AFFIX_ICONS21[badge],pt.x-60,pt.y+19,34,34)
				label(t(entry.type),pt.x-23,pt.y+21,86,33,23,tint if viable or chosen else LOW)
				hit.set_meta("affix21",badge)
				tip(hit,t(art)+"   ·   "+t(badge)+"\n"+t(badge+"info"))
			else:label(t(entry.type),pt.x-69,pt.y+21,138,33,23,tint if viable or chosen else LOW)
			if live and playable:
				panel(pt.x-72,pt.y-54,32,31,INK,border,10)
				label(str(j+1),pt.x-70,pt.y-54,28,30,19,SUN if chosen else MINT)
			if viable and not passed and entry.type!="cache":
				pic(entry.room,pt.x+46,pt.y-56,32,32)
				if entry.has("detour19"):
					pic(entry.detour19,pt.x+46,pt.y-20,32,32)
			if entry.has("secret") and not passed and viable:
				pic(entry.secret,pt.x-71,pt.y-19 if badge else pt.y+1,36,36)
			if passed:label("✓",pt.x+33,pt.y-57,37,35,25,MINT)
	if boss and playable:gate_choices(node)
	if boss and not s.seals.has(view_stage):
		label(t("sealplan17"),77,786,1207,42,22,LOW)
	elif node.has("detour19") and not node.has("secret"):
		label(t(node.detour19)+"   /   "+t(node.detour19+"info"),77,786,1207,42,22,SUN,1,true)
	elif node.has("secret"):
		label(t("seal17")+"   /   "+t(Run.Boss.HIDDEN[node.secret])+"      ·      "+t(node.secret+"hint"),77,786,1207,42,22,SUN)
	else:label(t("path8"),77,786,1207,42,22,LOW,1,true)
	var ready:bool=playable and view_stage==s.stage and view_lane in open
	var valid:bool=view_lane in reach.get(view_stage,[])
	var conflict:bool=s.contract==3 and node.challenge==2
	panel(1335,141,532,690,DIM,RIM,28,9)
	var state:=t("near8") if ready else (t("from8") if not playable and view_stage==s.stage and valid else (t("far8") if valid else t("blocked8")))
	label("%02d   /   "%view_stage+state.to_upper(),1360,157,482,46,24,col)
	var affix:String=node.get("affix21","")
	if affix:
		route_portrait(node.art,Vector2(1420,285),127)
		panel(1491,205,353,167,INK,TEAL,16)
		pic(AFFIX_ICONS21[affix],1502,211,45,45)
		label(t(affix),1556,214,278,39,26,SUN,0)
		label(t(affix+"info"),1507,258,320,103,22,CREAM,0,true,true)
	else:route_portrait(node.art,Vector2(1600,288),168)
	if boss:button(t("book17")+"  D",1371,255,124,59,"book17",0,TEAL,true,22)
	var title:=t(node.art) if node.type in ["boss","pack"] or node.art in Run.Combat.Intents.SOLO else (t("treasury") if free else (t("basic8") if node.type=="fight" else t(node.type)))
	if node.elite:title=(t(node.art) if node.art in Run.E.ELITES else title)+"  ·  "+item("c"+str(node.challenge))
	label(title,1358,378,486,55,37,CREAM)
	if free:
		label(t("peace8"),1358,434,486,43,26,col)
	else:
		var hp_title:=t("hp8") if view_stage==s.stage else t("baseHp")
		var hp_text:=hp_title+"  "+form(R.target(s,node,view_stage))
		var delta:=roundi((R.Scaling.at(s,view_stage)-1.)*100.)
		if delta:hp_text+=" (%+d%%)"%delta
		var hp_line:=label(hp_text+"   /   "+t("reward")+" +"+str(R.payout(s,node)),1358,434,486,43,26,col)
		tip(hp_line,t("adaptationHint" if view_stage==s.stage else "futureHpHint"))
	var hint:=t("loot8" if free else node.art+"info")
	if s.mode==3 and boss and not node.get("hidden",false):hint=t("wagerMap") if not node.get("rival",false) else t(node.art+"info")
	if node.elite:
		hint=item("c"+str(node.challenge),"desc")
		if node.challenge==8:hint+="  +"+str(node.shift)
		if node.challenge==9:hint+="  "+t("h"+str(node.limit))
		if R.victim(s,node):hint+="  "+item("r"+str(R.victim(s,node)))
	if node.art in Run.E.ELITES:hint+="  "+t(node.art+"info")
	if node.get("hidden",false):hint=t(node.art+"short17") if s.mode!=3 else t("wagerMap")
	if node.get("hidden",false):hint+="  "+t("sealsmall17")
	if not free and 98 in s.active and R.victim(s,node)!=98:
		hint+="   ·   "+t("pact16")+("  −1 / ×4" if r.attempts_for(node).pact else "  ×1")
	label(hint,1365,482,472,112,25,LOW,1,true,true)
	panel(1366,608,470,97,INK)
	if free:
		var ids:Array=[]
		if ready:
			var clone:Dictionary=s.duplicate(true)
			clone.route=node
			M.generate(clone,"treasury")
			for offer in clone.goods:ids.append("r"+str(offer.id) if offer.kind=="r" else offer.kind)
		else:
			for i in 3:ids.append("r"+str((63 if view_stage%5==1 else 66)+i))
		for i in 3:
			var icon:=pic(ids[i],1415+i*146,616,82,80)
			if ready and ids[i] in D.items:
				var choice_hand:int=([5,4,7] if view_stage%5==1 else [0,3,6])[i]
				tip(icon,t("h"+str(choice_hand))+" +1 LV    /    "+info(ids[i]))
			if not ready and int(ids[i].substr(1)) in s.owned:
				icon.modulate.a=.25
				label("?",1415+i*146,616,82,80,40,CREAM)
	elif boss and playable:
		var other:String=row[view_lane].art if node.get("rival",false) else R.rival(row[view_lane]).art
		var swap_btn:=button("",1366,608,470,97,"rival14",0,TEAL)
		pic(other,1374,612,87,87)
		label(t("swap14")+"   /   R",1475,610,337,39,22,MINT,0)
		label(t(other),1475,648,337,49,28,CREAM,0)
		tip(swap_btn,t("rivalRule14")+"\n"+t(other+"info"))
	elif node.has("detour19") and (playable or view_stage!=s.stage):
		var alt:bool=playable and view_stage==detour_stage19 and view_lane==detour_lane19
		for i in 2:
			var room_id:String=node.detour19 if i else node.room
			var y:=604+i*56
			var selected:=alt==bool(i)
			var active_color:=SUN if selected else TEAL
			var b:=button("",1366,y,470,52,"detour19",0,active_color,playable and view_stage==s.stage and view_lane in open and not selected)
			if selected:b.add_theme_stylebox_override("disabled",skin(INK,SUN,12,2))
			pic(room_id,1373,y+1,50,48)
			label(("✓   " if selected else "")+t(room_id),1438,y,316,52,24,SUN if selected else CREAM,0)
			label("B" if not selected and view_stage==s.stage and playable else "",1760,y,64,52,23,MINT)
			if i:tip(b,t(room_id+"info"))
			elif Run.E.special(room_id):tip(b,t(room_id+"info"))
	else:
		pic(s.route.room if view_stage==s.stage and not playable and s.route.lane==view_lane else node.room,1386,618,77,77)
		label(t("paid8"),1474,612,342,39,22,LOW,0)
		var active_room:String=s.route.room if view_stage==s.stage and not playable and s.route.lane==view_lane else node.room
		var room_label:=label((t("bonus8")+" + " if node.elite else "")+t(active_room),1474,647,342,48,26,SUN,0)
		if Run.E.special(active_room) or active_room in Run.Rooms.PLACES19:tip(room_label,t(active_room+"info"))
	if ready:
		button(t("challengeconflict" if conflict else ("free8" if free else "go8"))+("   ·   "+t("vault") if boss else "")+"   ›",1366,730,470,74,"node",view_lane,col,not conflict,31)
	else:button(t("here" if playable else "return8"),1366,730,470,74,"atlas_home" if playable else "back",0,TEAL)
	var quest:int=s.missions[s.stage-1]
	var taken:bool=s.contract>=0
	var desc:=t("mission")+"   /   "+t("deal"+str(quest))+"   ›   "+t("bonus"+str(quest))
	label(t("noquest") if free and ready else ("SEED   "+s.key if not playable and not taken else desc),70,846,1238,55,26,SUN if taken else CREAM,0)
	button(t("accepted")+"  ✓" if taken else t("accept"),1340,848,260,52,"mission",0,MINT if taken else TEAL,playable and not (free and ready),23)
	button(hand_title(),1618,848,245,52,"combos",0,TEAL,true,22)
	inventory(916,72)
	button(t("dice"),1485,924,364,54,"dice",0,TEAL,true,23)
	button(t("synergy"),1485,990,364,54,"links",0,TEAL,true,23)

func hand_title()->String:
	for i in 9:
		if Run.G.evo(s,i):return t("levelup")+"  ↑"
	return t("combos")


func trophy_button(x:float,y:float)->void:
	var title:=t("trophies12")+"   "+str(s.stats.trophies.size())+"/"+str(3 if s.endless else mini(3,int(s.goal/5.)))+"    T"
	var btn:=button(title,x,y,282,62,"trophies",0,TEAL,true,24)
	tip(btn,t("trophyGuide12"))


func gate_node()->Dictionary:
	var node:Dictionary=s.map[view_stage-1][view_lane]
	var secret:String=s.stats.hidden.get(view_stage,hidden_id if hidden_stage==view_stage and s.phase=="map" else "")
	if secret:return Run.Boss.hidden(s,node,view_stage,secret)
	if s.stats.rivals.has(view_stage) or (s.phase=="map" and alt_stage==view_stage):return R.rival(node)
	return node

func gate_choices(node:Dictionary)->void:
	var choices:Array=s.seals.get(view_stage,[])
	var x:=point8(view_stage,view_lane).x-104
	for i in choices.size():
		var art:String=choices[i]
		var y:=610+i*82
		var active:bool=node.art==art
		var pick:=button("",x,y,208,72,"gate17",art,SUN if active else TEAL)
		pic(art,x+4,y+6,60,60)
		label(("✓  " if active else "")+t("hidden17")+"  S",x+66,y+3,133,30,19,INK if active else MINT,0)
		label(t(art),x+66,y+32,135,34,21,INK if active else CREAM,0)
		tip(pick,t(art+"info")+"  "+t("sealhelp17"))

func guide_page()->void:
	var move:Array=Run.Boss.MOVES[guide_id]
	var ice:bool=move[0]=="ice17"
	var tone:=BLUE if ice else Color("ff91b5")
	var hidden:bool=guide_id in Run.Boss.HIDDEN.values()
	header(t("book17")+"   /   "+t(guide_id))
	panel(76,156,614,842,DIM,tone,28,8)
	panel(106,188,554,412,INK,TEAL,25)
	route_portrait(guide_id,Vector2(383,386),332)
	label(t(guide_id),113,621,540,65,41,tone)
	label(t(guide_id+"info"),127,701,512,142,28,CREAM,1,true,true)
	if hidden:label(t("sealhelp17"),127,841,512,127,23,SUN,1,true,true)
	else:label(t("rivalRule14" if guide_id in Run.E.RIVALS else "sealplan17"),127,841,512,127,23,LOW,1,true,true)
	panel(725,156,1116,356,PANEL,TEAL,23)
	label(t("pattern17")+"    /    "+t("phase17")+"  II",764,177,1007,60,35,SUN,0)
	label(t("phasehelp17"),766,240,1025,106,26,CREAM,0,true,true)
	for j in 3:pic("d"+str(4 if ice or j!=2 else 3),766+j*103,372,89,89)
	label(t("icecast17" if ice else "hexcast17"),1099,339,690,148,25,LOW,0,true,true)
	panel(725,539,1116,459,DIM,tone,23)
	pic(move[0],761,562,109,109)
	label(t(move[0])+"    /    "+t("counterI17" if hidden else "counterII17"),896,563,892,53,33,tone,0)
	label(t("pair17" if move[1]==1 else "triple17"),896,615,894,48,26,LOW,0)
	label(t(move[0]+"info"),768,671,1027,114,27,CREAM,0,true,true)
	panel(756,800,1049,168,INK)
	label(t("defend17"),780,805,993,55,28,MINT,0)
	label(t(guide_id+"stop")+"  "+t("prevent17"),780,860,994,96,26,CREAM,0,true,true)
