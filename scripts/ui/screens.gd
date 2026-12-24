extends "res://scripts/ui/shop.gd"

const MenuFace=preload("res://scripts/ui/menu_face.gd")

func menu_button(key:String,x:int,y:int,w:int,h:int,sz:int,arg:Variant=0)->void:
	var title:="RU / EN" if key=="setting" else t("hall15" if key=="hall" else key)
	var enabled:=key!="continue" or not restored.is_empty()
	var b:=button(title,x,y,w,h,key,arg,TEAL,enabled,sz)
	var face:=MenuFace.new()
	b.add_child(face)
	var font_size:=fit(HEAD,title.to_upper(),sz,w-face.padding(key,h))
	face.setup(b,key,mini(font_size,int(h*.52)),not prefs.reduced and prefs.speed!=2)

func menu() -> void:
	pic("textures/logo",86,10,650,319)
	menu_button("continue",125,355,577,117,54)
	menu_button("new",125,495,577,114,54)
	menu_button("learn",123,640,281,83,30)
	menu_button("journal",425,640,281,83,30)
	menu_button("stats",123,745,281,83,30)
	menu_button("options",425,745,281,83,30)
	menu_button("exit",257,863,307,74,36)
	menu_button("drills20",1018,965,264,66,24)
	menu_button("gallery18",1300,965,357,66,24,22)
	if prefs.tray3d:menu_button("hall",743,965,257,66,23)
	menu_button("setting",1676,965,204,66,24,"lang")
	var version:=str(ProjectSettings.get_setting("application/config/version")).trim_suffix("-dev")
	label("BLOCK ROLLERS    /    "+version+"     •     D E V",124,975,580,46,21,CREAM)
	if error:label(t(error),72,299,688,51,23,RED)

func reward_page() -> void:
	if Run.T.choices(s):
		trophy_gallery(true)
		return
	header(t("won"),false,true,855)
	trophy_button(1256,43)
	panel(386,393,1148,508,DIM,TEAL,27,9)
	var secret:bool=Run.E.unlocked(s)
	var next_room:String=s.side.prize if s.side.prize else ("rare" if s.bonus else (s.route.secret if secret else s.route.room))
	gilt("pedestal",855,449,210,41,PANEL,SUN)
	pic(next_room,882,325,156,156)
	if secret:
		panel(404,222,353,194,INK,MINT)
		pic("chip" if s.route.secret==next_room else s.route.secret,533,237,95,95)
		label(t("seal17"),419,324,324,38,22,MINT)
		label(t(Run.Boss.HIDDEN[s.route.secret]),419,363,324,43,27,SUN)
	label(t("stage")+"  %02d"%s.stage+"     /     "+form(s.bank)+"   ≥   "+form(s.target),452,488,1016,76,45,CREAM)
	tip(label(t("reward")+"    +"+str(s.paid_out)+("   /   "+t("cleanbonus") if s.banks>=2 and not s.busts else ""),528,588,864,63,38,SUN),t("clean"))
	if s.fight.get("prize",0) or s.fight.get("cleared",0):
		var reward:=t("wagerCash") if s.fight.prize else t("wagerClean")
		label(t("wagerWon")+"   "+reward,585,551,750,39,23,MINT)
	elif s.fight.get("tax",0)>0:
		label("−"+str(s.fight.tax)+" "+t("steal8"),585,548,750,39,23,RED)
	if s.contract>=0:label(t("mission")+"   /   "+(t("bonus"+str(s.contract)) if s.side.done else t("miss")),512,648,896,54,26,MINT if s.side.done else LOW)
	if s.route.type=="boss" and Run.T.SETS.has(s.stage):
		for rid in s.stats.trophies:
			if rid in Run.T.SETS[s.stage]:
				var key:="r"+str(rid)
				tip(pic(key,652,830,54,54),info(key))
				label(t("trophyActive12")+"   ·   "+item(key),720,832,607,51,26,MINT,0)
	if s.fight.has("gamble"):
		var result:Dictionary=s.fight.gamble
		panel(1163,222,342,194,INK,TEAL)
		pic("d"+str(result.die),1288,240,92,92)
		label("%+d"%result.delta,1172,328,324,41,29,MINT if result.delta>0 else RED)
		var total:=label(t("net14")+"   +"+str(s.paid_out+result.delta),1172,368,324,42,23,CREAM)
		tip(total,t("betResult14"))
	elif Run.E.stake(s)>0:
		panel(1163,211,342,216,DIM,RIM)
		pic("bet14",1275,221,108,108)
		var bet:=button(t("risk14")+"  "+str(Run.E.stake(s))+"   G",1181,338,300,67,"bet14",0,SUN,true,27)
		tip(bet,t("bet14info")%Run.E.stake(s))
	button(t(next_room)+"   ›",531,714,858,102,"advance",0,SUN,true,39)
	button(t("pause"),780,947,360,68,"pause")

func summary(data:Dictionary) -> Dictionary:
	return {"elements22":data.get("elements22",[]),"key":data.key,"deficit":data.bank<data.target,"kit":data.kit,"mode":data.mode,"stage":data.stage,"stats":data.stats,"dice":data.dice,"elapsed":data.elapsed,"diff":data.diff,"won":data.phase=="victory" or data.endless,"active":data.active,"cost":data.cost,"plus":data.plus,"rule":0}

func end_screen(data:Dictionary) -> void:
	var st:Dictionary=data.stats
	var title:="blockWin" if page=="victory" else "blockLoss"
	if page=="record":title="victory" if data.won else "lost"
	header(t(title),page=="record",false,236 if page=="record" and st.has("trophies") else 480)
	if page!="record":trophy_button(1590,42)
	elif st.has("trophies"):
		button(t("trophies12")+"   "+str(st.trophies.size())+"    T",619,42,246,62,"trophies",0,TEAL,true,24)
	var mode_title:=t("mode"+str(data.mode))
	if data.get("diff",0)==D.TEST_DIFFICULTY:mode_title+=" · "+t("testDifficulty")
	panel(882,42,692,63,DIM,RIM)
	label(mode_title+"   /   "+t("set"+str(data.kit))+"   /   "+t("mission")+"  "+str(st.contracts),894,42,668,63,26,SUN)
	panel(75,158,871,752,DIM,TEAL)
	var vals:=[str(data.stage),form(st.best),str(st.rolls),str(st.busts),str(st.hot),form(st.mult),str(st.earned),t("h"+str(st.hands.find(st.hands.max()))) if st.hands.max() else "—","%02d:%02d"%[int(data.elapsed/60.0),int(data.elapsed)%60],data.key]
	for i in vals.size():
		var y:=166+65*i
		label(t(["stage","best","rolls","bolts","HOT DICE","mult","chips","favorite","duration","SEED"][i]),110,y,360,65,28,LOW,0)
		label(vals[i],473,y,434,65,31,SUN if i==1 else CREAM,2)
	if page!="record":
		var line:String=talk.outcome(self,page=="victory")
		if line:
			panel(91,830,838,66,SUN if page=="victory" else CREAM,INK,4,4)
			label(line,107,831,806,62,27,INK,1,false,true)
	panel(976,158,865,752,PANEL,TEAL)
	label(t("relics"),1015,184,758,49,32,MINT,0)
	if data.get("deficit",false) and page!="victory":label(t("lostcause"),1340,184,438,49,25,RED,2)
	var items:Array=st.get("trophies",[]).duplicate()
	for rid in st.used:
		if rid not in items:items.append(rid)
	for i in mini(24,items.size()):
		var key:="r"+str(items[i])
		tip(pic(key,1013+(i%8)*99,255+int(i/8.0)*80,78,78),info(key))
	label(t("dice"),1015,501,220,49,32,MINT,0)
	if st.has("bosses"):
		label(t("visited8")+"   "+t("boss")+" "+str(st.bosses)+"   /   "+t("elite")+" "+str(st.elites)+"   /   "+t("cache")+" "+str(st.caches),1195,501,597,49,23,LOW,2)
	for j in 5:
		var d:Dictionary=data.dice[j]
		for f in 6: pic("d"+str(d.faces[f]),1016+70*f,559+j*65,58,58)
		label(item("m"+str(d.trait_id)) if d.trait_id else t("plain"),1461,559+j*65,345,58,25,LOW,0)
	if page!="record":
		button(t("menu"),76,947,236,82,"finish")
		button(t("dice"),329,947,244,82,"dice")
		if s.phase=="victory":button(t("endless"),1425,947,416,82,"advance",0,MINT)
		else:button(t("startover"),1425,947,416,82,"again",0,MINT)
	button(t("analysis19"),591,947,387,82,"report19")
	var replay:=button(t("replay19"),995,947,412,82,"retry19",false,SUN)
	if data.mode==1:tip(replay,t("daily19"))

func journal() -> void:
	header(t("journal" if tab<5 else "stats"),true,false,662)
	button(t("achievements")+"   /   "+t("synergy"),1041,41,544,64,"collection",0,SUN)
	var tabs:=["relics","mods","combos","challenges","difficulty","history","records"]
	for i in tabs.size():
		button(t(tabs[i]),70+i*256,149,239,65,"tab",i,MINT if tab==i else TEAL,true,24)
	var count:int=[Run.Builds.LAST,25,9,10,D.balance.difficulty.size()+1,profile.history.size(),0][tab]
	if tab==6:
		for i in 3:
			panel(116+i*579,342,538,418,PANEL,TEAL)
			label(t(["runs","wins","best"][i]),140+i*579,412,490,88,36,LOW)
			label(form([profile.runs,profile.wins,profile.best][i]),140+i*579,526,490,142,71,SUN)
		return
	if count==0: label(t("none"),240,409,1440,146,52,LOW)
	for i in mini(8,count-offset):
		var id:int=offset+i
		var x:=75+897*(i%2)
		var y:=263+171*int(i/2.0)
		panel(x,y,872,151,PANEL,TEAL)
		if tab==5:
			var rec:Dictionary=profile.history[id]
			var prefix:=t("testDifficulty")+"   /   " if rec.get("diff",0)==D.TEST_DIFFICULTY else ""
			button(prefix+t("stage")+" "+str(rec.stage)+"    /    "+rec.key+"   ›",x+22,y+21,828,104,"record",id,TEAL)
		elif tab==4:
			var test:=id==D.TEST_DIFFICULTY
			var title:=t("testDifficulty") if test else t("difficulty")+"   "+str(id+1)
			var status:=t("testRules") if test else (t("locked") if id>profile.unlocked else "✓")
			label(title,x+27,y+13,777,54,30,MINT,0)
			label("×"+str(D.balance.difficulty[D.difficulty_index(id)])+"    "+status,x+27,y+75,782,50,26,LOW,0)
		elif tab==2:
			for j in HANDS[id].size(): pic("d"+str(HANDS[id][j]),x+16+69*j,y+41,63,63)
			var c:Array=D.balance.combos[id]
			label(t("h"+str(id))+"     "+form(c[0])+" × "+form(c[1]),x+396,y+42,453,67,31)
		else:
			var key:String=["r","m","","c"][tab]+str(id+1)
			pic(key,x+16,y+18,114,114)
			if D.items[key].has("example"):relic_help(key,x+805,y+10)
			label(item(key)+("    ✓" if key in profile.found else ""),x+146,y+10,650,42,29,TIER[int(D.items[key].tier)],0)
			label(item(key,"desc"),x+146,y+53,699,87,22,CREAM,0,true,true)
	if count>8:
		button("‹",659,973,145,67,"offset",offset-8,TEAL,offset>0,40)
		label("%d / %d"%[int(offset/8.0)+1,ceili(count/8.0)],820,973,280,67)
		button("›",1116,973,145,67,"offset",offset+8,TEAL,offset+8<count,40)

func settings() -> void:
	header(t("options"),true,false,296)
	button(t("tray3d")+"   /   "+t("on" if prefs.tray3d else "off"),681,41,306,64,"setting","tray3d",TEAL,true,24)
	var themes:=button(t("look")+"   /   "+t("look"+str(prefs.look)),1004,41,575,64,"setting","look",TEAL,profile.unlocked>0)
	if not profile.unlocked:tip(themes,t("locked"))
	var list:=["lang","master","music","sound","speed","reduced","crt","grain","chroma","particles","flash","shake","mode","size","vsync","fps","scale","keys","materials","reflections","reactions"]
	for i in list.size():
		var k:String=list[i]
		var x:=82+888*(i%2)
		var y:=136+84*int(i/2.0)
		panel(x,y,856,79,PANEL)
		var title:String={"lang":"language","mode":"window","vsync":"VSync","crt":"CRT","fps":"FPS"}.get(k,k)
		label(t(title),x+27,y+4,380,72,29,LOW,0)
		var txt:=str(prefs[k])
		match k:
			"lang": txt=["Русский","English"][prefs.lang]
			"speed": txt=t(["slow","fast","instant","cinema20"][prefs.speed])
			"mode": txt=t(["window","full","border"][prefs.mode])
			"size": txt=["1280 × 720","1600 × 900","1920 × 1080","2560 × 1440"][prefs.size]
			"materials":txt=t(["low18","mid18","high18"][prefs.materials])
			"keys": txt="›"
			"music","master","sound","scale":
				txt=str(roundi(prefs[k]*(100 if k=="scale" else 1)))+"%"
				button("−",x+427,y+10,89,58,"decrease",k)
				button("+",x+748,y+10,89,58,"setting",k)
				label(txt,x+520,y+5,226,72,30)
				continue
			_:
				if prefs[k] is bool: txt=t("on" if prefs[k] else "off")
		var soft:bool=k=="reflections" and prefs.materials==0
		var setting_btn:=button(t("off") if soft else txt,x+427,y+10,410,58,"setting",k,SAPPHIRE if prefs[k] is bool and prefs[k] else TEAL,not soft,27)
		if k=="speed":tip(setting_btn,t("cinemaInfo20"))
		if k=="materials" or soft:tip(setting_btn,t("mathelp18"))

func controls() -> void:
	header(t("keys"))
	var i:=0
	for k in prefs.keys:
		var y:=194+i*129
		label(t(k),300,y,560,89,36,LOW,0)
		button(t("press") if rebind==k else OS.get_keycode_string(prefs.keys[k]),900,y,625,88,"bind",k,SUN if rebind==k else TEAL)
		i+=1

	label(t("shortcuts8"),128,933,1664,92,25,MINT,1,true,true)

func paused() -> void:
	header(t("pause"))
	panel(571,184,779,731,DIM,TEAL)
	for i in 5:
		var key:String=["resume","options","journal","copy","saves"][i]
		button(t(key),636,231+i*129,648,89,"back" if not i else key,0,SUN if i==0 else TEAL,true,35)

var trophy_stage:=0

func trophy_gallery(picking:bool)->void:
	var archived:bool=not picking and not stack.is_empty() and stack.back()[0]=="record"
	var data:Dictionary=profile.history[index] if archived else s
	var chapter:=int(data.stage/5.)-1 if picking else trophy_stage
	var depth:int=(chapter+1)*5
	var boss:String=data.stats.get("rivals",{}).get(depth,"boss"+str(chapter+1))
	var choices:Array=Run.T.SETS[depth]
	header(t("trophyPick12" if picking else "trophies12"),not picking,not archived,520 if archived else 1110)
	if archived:label(t("history")+"   /   "+str(data.key),903,39,670,69,28,SUN,2)
	if picking:
		panel(130,152,1660,160,DIM,TEAL,25)
		route_portrait(boss,Vector2(224,230),150)
		label(t(boss),321,171,493,58,39,CREAM,0)
		var reward:=t("reward")+"    +"+str(s.paid_out)
		if s.fight.orders:reward+="     /     "+t("ordersPaid12")+"  +"+str(s.fight.orders)
		label(reward,321,242,506,46,26,SUN,0)
		label(t("trophyHint12"),862,164,875,135,31,MINT,0,true,true)
	else:
		for i in 3:
			var x:=130+564*i
			var icon:String=data.stats.get("rivals",{}).get(5*(i+1),"boss"+str(i+1))
			var selected_tab:bool=i==chapter
			var card:=button("",x,154,531,145,"trophy_chapter",i,PANEL)
			card.add_theme_stylebox_override("normal",skin(PANEL,MINT if selected_tab else TEAL,20,5))
			route_portrait(icon,Vector2(x+76,226),126)
			label(t("stage")+"  %02d"%((i+1)*5),x+158,177,351,36,23,SUN,0)
			label(t(icon),x+158,218,347,55,33,MINT if selected_tab else CREAM,0)
	for i in 3:
		var x:=130+564*i
		var rid:int=choices[i]
		var key:="r"+str(rid)
		var taken:bool=rid in data.stats.trophies
		var accent:Color=[MINT,BLUE,SUN][i]
		if picking:
			var area:=button("",x,345,531,465,"take_trophy",i,TEAL)
			area.focus_mode=Control.FOCUS_NONE
			buttons.erase(area)
		item_card(key,x,345,531,465)
		if picking:
			var digit:=label(str(i+1),x+17,361,52,52,29,accent)
			digit.add_theme_stylebox_override("normal",skin(INK,accent,13))
			button(t("take"),x,836,531,87,"take_trophy",i,SUN,true,35)
		else:
			panel(x,835,531,87,DIM,MINT if taken else TEAL)
			var state:=t("trophyEmpty12")%depth
			if archived:state=t("notPicked" if depth<data.stage else "trophyUnavailable12")
			elif depth>s.goal and not s.endless:state=t("trophyUnavailable12")
			elif s.stage==depth and Run.T.choices(s):state=t("trophyPick12")
			elif s.phase=="lost" and s.stage<=depth:state=t("trophyUnavailable12")
			elif s.stage>depth or (s.stage==depth and not Run.T.choices(s) and s.phase in ["shop","room","reward"]):state=t("notPicked")
			if taken:state="✓   "+t("trophyUses12")+"   "+str(data.stats.trophy_hits.get(rid,0))
			label(state,x+14,844,503,69,26,MINT if taken else LOW)
	if picking:button(t("pause"),777,963,364,71,"pause")
	else:label(t("trophyHistory12" if archived else "trophyGuide12"),173,950,1574,97,26,LOW,1,true,true)

func bet_page()->void:
	header(t("bet14"),true,true,930)
	var wager:=Run.E.stake(s)
	panel(212,157,1496,740,DIM,TEAL,30,7)
	pic("bet14",825,164,270,237)
	label(t("bet14info")%wager,374,408,1172,127,33,CREAM,1,true,true)
	for j in 2:
		var x:=338+j*665
		var choice:=button("",x,571,580,247,"gamble14",j,PANEL)
		choice.add_theme_stylebox_override("normal",skin(PANEL,[MINT,SUN][j],22,6))
		label(str(j+1)+"   ·   "+t("lower14" if not j else "higher14"),x+22,586,536,64,36,[MINT,SUN][j])
		for i in 3:pic("d"+str(j*3+i+1),x+76+152*i,670,123,123)
	button(t("cancel14")+"    Esc",628,933,664,78,"back",0,MINT)
