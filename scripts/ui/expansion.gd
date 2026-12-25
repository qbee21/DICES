extends "res://scripts/ui/elements22.gd"

var starter:=0
var mode:=0
var evo_id:=0
var sacrifice:=0
var second:=0
var celebration:Array=[]

func today()->String:return "DICES-"+Time.get_date_string_from_system(true)

func show_special()->void:
	match page:
		"room":room()
		"push":push_page()
		"evolve":evolution()
		"tricks":tricks()
		"collection":collection()

func daily_practice()->bool:
	return mode==1 and diff==D.TEST_DIFFICULTY

func difficulty_available(id:int)->bool:
	if id==D.TEST_DIFFICULTY:return true
	if mode==1:return id==0
	var ascent:=D.ascent(id)
	return ascent>0 and ascent<=profile.ascent_unlocked

func setup_run()->void:
	header(t("new"))
	for i in 4:
		button(t("mode"+str(i)),91+i*440,159,418,70,"mode",i,MINT if mode==i else TEAL)
	panel(90,265,978,682,DIM,TEAL,23,9)
	label(t("kits").to_upper(),127,295,420,51,27,LOW,0)
	var enabled:=mode!=1
	var title:=t("elements22")+"    "+str(loadout22.size() if enabled else 0)+" / 2"
	var e:=button(title,594,281,437,65,"elements22",0,MINT if enabled and loadout22 else TEAL,enabled,26)
	e.set_meta("elements22",true)
	if enabled:
		for i in loadout22.size():pic(loadout22[i],600+i*369,289,44,47)
	else:tip(e,t("dailyOff22"))
	for i in 10:
		var x:=127+int(i/5.0)*467
		var y:=367+i%5*109
		var unlocked:bool=not i or (i-1 in profile.ach and mode!=1)
		var b:=button("",x,y,437,88,"starter",i,SUN if starter==i else TEAL,unlocked)
		pic("set"+str(i),x+10,y+5,77,77).modulate.a=1.0 if unlocked else 0.43
		label(t("set"+str(i)),x+93,y+4,326,48,30,INK if starter==i else (CREAM if unlocked else LOW),0)
		var line:=t("select") if unlocked else t("ach"+str(i-1))
		if mode==1 and i:line="UTC"
		if starter==i:line="✓"
		label(line,x+95,y+48,318,33,19,INK if starter==i else LOW,0,true)
		tip(b,t("kit"+str(i)))
	panel(1095,265,734,682,PANEL,TEAL,23,9)
	pic("set"+str(starter),1129,294,104,104)
	label(t("set"+str(starter)),1250,297,535,65,41,SUN,0)
	label(t("kit"+str(starter)),1250,361,527,78,23,CREAM,0,true,true)
	label(t("dailyPractice" if daily_practice() else "rules"+str(mode)),1140,443,638,85,24,LOW,0,true,true)
	label(t("difficulty").to_upper(),1140,536,260,39,23,MINT,0)
	if mode==1:
		button("1",1138,583,76,65,"diff",0,MINT if diff==0 else TEAL,true,30)
	else:
		for i in D.ASCENT_LEVELS:
			var id:=D.FIRST_ASCENT+i
			var allowed:=difficulty_available(id)
			var b:=button(str(i+1),1138+88*i,583,76,65,"diff",id,MINT if id==diff else TEAL,allowed,30)
			var hint:=t("ascent"+str(i+1))
			if not allowed:hint+="\n"+t("locked")
			tip(b,hint)
	var description:=t("testRules" if diff==D.TEST_DIFFICULTY else ("dailyLevel" if mode==1 else "ascent"+str(D.ascent(diff))))
	label(description,1140,649,636,26,19,LOW,0,true)
	var test:=button(t("testDifficulty"),1578,583,198,65,"diff",D.TEST_DIFFICULTY,MINT if diff==D.TEST_DIFFICULTY else TEAL,true,26)
	tip(test,t("testHelp"))
	label("SEED",1137,672,520,36,23,LOW,0)
	if mode==1:label(today(),1140,711,640,68,31,CREAM,0)
	else:
		input=edit(seed_text,1138,716,405,63)
		input.placeholder_text=t("random")
		input.text_changed.connect(func(v):seed_text=v)
		button(t("random"),1558,716,219,63,"random",0,TEAL,true,24)
	var allowed:bool=mode!=1 or daily_practice() or today() not in profile.days
	button(t("start")+"   ›" if allowed else t("dayused"),1138,826,638,82,"start",0,MINT,allowed,34)
	if restored:label(t("replace"),1100,960,727,61,23,SUN)

func collection()->void:
	header(t("journal"))
	for i in 3:
		button(t(["achievements","etch","synergy"][i]),85+i*585,158,560,71,"tab",i,MINT if tab==i else TEAL)
	if tab==2:
		var equipped:=D.relics(s) if s else []
		for row in mini(5,Run.K.SETS.size()-offset):
			var i:int=row+offset
			var y:=254+row*135
			var group:Array=Run.K.SETS[i]
			var key:="y"+str(i+1)
			var active:=Run.K.has_set(equipped,i)
			var count:=0
			for rid in group:
				if rid in equipped:count+=1
			var col:=MINT if active else (SUN if count else LOW)
			panel(86,y,1728,124,PANEL,MINT if active else TEAL,20,4)
			pic(key,98,y+7,111,111)
			label(item(key),237,y+12,445,53,32,col,0)
			var status:=t("active13") if active else t("missing13")+"   %d/%d"%[count,group.size()]
			if not s:status="✓" if key in profile.found else t("link13")
			label(status,238,y+66,426,37,23,col,0)
			label(item(key,"desc"),684,y+7,689,108,25,CREAM,0,true,true)
			for j in group.size():
				var rid:int=group[j]
				var name:="r"+str(rid)
				var x:=1684-123*(group.size()-j-1)
				panel(x,y+9,106,106,INK,MINT if rid in equipped else TEAL)
				tip(pic(name,x+6,y+14,94,94),info(name))
				if rid in equipped:label("✓",x-3,y+77,35,35,22,MINT)
		label(t("links13"),101,943,1249,90,25,LOW,0,true,true)
		button("‹",1377,954,116,70,"offset",offset-5,TEAL,offset>0)
		label("%d / %d"%[int(offset/5.)+1,ceili(Run.K.SETS.size()/5.)],1493,954,192,70,30)
		button("›",1688,954,117,70,"offset",offset+5,TEAL,offset+5<Run.K.SETS.size())
		return
	var count:=16 if not tab else 11
	for i in mini(8,count-offset):
		var id:int=i+offset
		var x:=80+(i%2)*897
		var y:=264+int(i/2.0)*166
		var key:="f"+str(id+1)
		var found:bool=id in profile.ach if not tab else key in profile.found
		panel(x,y,863,151,PANEL,MINT if found else TEAL)
		var asset:=key if tab else ("set"+str(id+1) if id<9 else "trophy")
		pic(asset,x+20,y+16,118,118).modulate.a=1.0 if found or tab else 0.45
		var txt:=t("ach"+str(id)) if not tab else item(key)
		var desc:=item(key,"desc") if tab else (t("kits")+"   /   "+t("set"+str(id+1)) if id<9 else t("achievements")+"   "+str(id+1))
		label(("✓   " if found else "")+txt,x+158,y+14,668,52,29,SUN if found else CREAM,0)
		label(desc,x+158,y+67,677,71,23,LOW,0,true,true)
	button("‹",615,956,176,72,"offset",0,TEAL,offset!=0)
	label(str(1+int(offset/8.0))+" / 2",812,959,284,70)
	button("›",1122,956,176,72,"offset",8,TEAL,offset==0)

func evolution()->void:
	var tier:=Run.G.evo(s,evo_id)
	header(t("evo")+"   /   "+t("h"+str(evo_id)))
	label(t("evo"+str(tier))+"    •    LV "+str(s.levels[evo_id]),248,162,1424,87,46,SUN)
	for i in 3:
		var x:=113+i*579
		var suffix:=str(tier)+str(i)
		var desc:="path"+str(evo_id) if suffix=="10" else "branch"+suffix
		if evo_id==2 and suffix=="20":desc="pairBoost"
		panel(x,300,533,563,PANEL,[MINT,SUN,BLUE][i],25,9)
		pic(["up","chip","y1"][i] if tier==1 else ["r36","y2","r19"][i],x+169,353,195,195)
		label(t("pairMaster") if evo_id==2 and suffix=="20" else t("evo"+suffix),x+32,588,469,69,38,CREAM)
		label(t(desc),x+46,663,441,162,27,LOW,1,true,true)
		button(t("select"),x,892,533,85,"branch",i+1,[MINT,SUN,BLUE][i])

func tricks()->void:
	header(t("tricks"))
	label(t("edits13")+"   "+str(Run.Builds.charges(s,D.relics(s))),940,44,586,65,28,MINT,2)
	var ids:=D.relics(s)
	for i in s.values.size():
		var x:int=86+352*i
		panel(x,182,323,670,PANEL,TEAL)
		pic("d"+str(s.values[i]),x+70,223,180,180)
		if r.iced(i):
			pic("ice17",x+102,470,122,122)
			label(t("bossFreezeHelp" if s.route.type=="boss" else "ice17info"),x+21,605,281,210,24,BLUE,1,true,true)
			continue
		var can:bool=Run.Builds.charges(s,ids)>0
		button("−1",x+19,453,133,77,"trick",[-1,i],BLUE,can and s.values[i]>1)
		button("+1",x+170,453,133,77,"trick",[1,i],MINT,can and s.values[i]<6)
		button(t("release"),x+19,568,284,83,"trick",[3,i],SUN,57 in ids and not s.released and bool(s.locked&(1<<i)))
		button(t("carry")+("  ✓" if s.mark==i else ""),x+19,685,284,83,"trick",[2,i],MINT,56 in ids)
	for i in 3:
		var key:="r"+str([89 if 89 in ids else 51,57,56][i])
		tip(pic(key,158+570*i,882,94,94),info(key))
		label(item(key,"desc"),257+570*i,874,437,126,21,LOW,0,true,true)

func push_page()->void:
	header(t("mission"),false,true)
	panel(248,169,1424,762,DIM,TEAL)
	pic("contract",796,222,328,253)
	label(t("deal"+str(s.contract))+"   /   "+t("bonus"+str(s.contract)),304,477,1312,80,40,SUN)
	label(t("warning"),425,563,1070,112,29,CREAM,1,true,true)
	label(t("saved")+"   "+form(s.bank)+"     •     "+t("tries")+"   "+str(s.tries)+"     •     "+t("bolts")+"   "+str(s.bolts)+" / 3",346,682,1228,56,28,LOW)
	button(t("secure"),393,787,546,90,"push",false,MINT)
	button(t("push"),981,787,546,90,"push",true,RED)

func room()->void:
	if s.free in ["forge","grandforge"] and not s.event.done:
		forge_page19()
		return
	if s.free in Run.Rooms.PLACES19 and s.free!="grandforge":
		special_room19()
		return
	if Run.E.special(s.free):
		encounter_page()
		return
	var ev:Dictionary=s.event
	header(t(s.free),false,true)
	panel(94,159,1732,685,PANEL,TEAL)
	pic(s.free,144,236,400,400)
	label(t(s.free+"info"),631,184,1112,145,32,CREAM,0,true,true)
	if ev.done:
		label(t("done")+"    ✓",603,358,1110,93,51,MINT)
		if ev.roll:pic("d"+str(ev.roll),860,484,178,178)
		label("+"+str(ev.gain) if ev.gain else t(s.free),1067,486,532,167,48,SUN)
	elif s.free in ["arcade","casino"]:
		var arcade:bool=s.free=="arcade"
		if arcade:pic("d"+str(ev.roll),1043,344,185,185)
		else:pic("chip",1043,344,185,185)
		for j in 2:
			button(t((["lower","higher"] if arcade else ["even","odd"])[j]),684+505*j,613,470,104,"action",j,[MINT,SUN][j],arcade or s.chips>=3)
	else:
		var list:Array=s.active+s.reserve
		if list.is_empty() or (s.free!="pawn" and list.size()<2):label(t("needRelic" if s.free=="pawn" else "needTwo"),644,551,1032,86,26,RED,0)
		for i in list.size():
			var rid:int=list[i]
			var key:="r"+str(rid)
			var x:=632+178*(i%6)
			var y:=351+151*int(i/6.0)
			var b:=button("",x,y,153,126,"sac",rid,RED if rid==sacrifice else (MINT if rid==second else TEAL))
			pic(key,x+21,y+7,111,111)
			tip(b,info(key))
		var msg:=t("take2") if s.free!="pawn" else t("sell")
		if sacrifice in list:
			msg=t("sacrifice")+"   "+item("r"+str(sacrifice))
			if s.free=="pawn":msg+="   +"+str(maxi(4,int(s.paid.get(sacrifice,0)*1.5)))
			if second in list:msg+="   /   "+(t("improve")+"   " if s.free=="altar" else "")+item("r"+str(second))
		label(msg,638,670,1083,63,28,SUN,0)
		if s.free=="scrap" and ev.offer:label("›   "+item("r"+str(ev.offer)),639,740,1097,65,29,MINT,0)
		button(t("use"),1093,893,363,92,"action",0,SUN,sacrifice in list and (s.free=="pawn" or second in list))
	button(t("pause"),95,893,274,92,"pause")
	button(t("dice"),392,893,274,92,"dice")
	button(t("next")+"   ›",1484,893,342,92,"advance",0,MINT)


func encounter_page()->void:
	var name14:String=s.free
	var ev:Dictionary=s.event
	header(t(name14),false,true)
	panel(162,157,1596,211,DIM,TEAL,22)
	pic(name14,185,159,209,204)
	label(t(name14+"info"),449,170,1232,116,31,CREAM,0,true,true)
	label(t("stage")+"  %02d"%s.stage+"      /      "+t("bolts")+"  %d / 3"%s.bolts+"      /      "+t("active")+"  %d / %d"%[s.active.size(),M.capacity(s)],449,290,1221,59,25,SUN,0)
	var icons:Array={
		"spring14":["u3","chip"],"press14":["level","d5"],"toll14":["r91","chip"],
		"fire14":["d6","d1"],"crypt14":["boss1","chip"],"tower14":["body","level"],
		"smith14":["up","slot"],"dealer14":["r91","u2"]}[name14]
	var names:=[t(name14+"a"),t(name14+"b")]
	if name14=="smith14" and ev.upgrade:
		icons[0]="r"+str(ev.upgrade)
		names[0]=item(icons[0])+"    ›    "+("II" if s.ranks.get(ev.upgrade,1)==1 else "III")
		if ev.done and ev.pick==0:names[0]=item(icons[0])+"    "+str(s.ranks[ev.upgrade])
	if name14=="dealer14" and ev.rid:
		icons[0]="r"+str(ev.rid)
		names[0]=item(icons[0])+"    /    "+item(icons[0],"desc")
	if name14=="press14":names[0]+="    ·    "+t("h"+str(ev.hand))
	if name14=="tower14":names[1]+="    ·    "+t("h"+str(ev.hand))
	for i in 2:
		var x:=162+i*815
		var ok:=Run.E.allowed(s,i)
		var selected14:bool=ev.pick==i
		var col:=MINT if selected14 or (ok and not i) else SUN if ok else LOW
		panel(x,400,781,399,PANEL,col if selected14 or ok else TEAL,26,8)
		var icon:=pic(icons[i],x+282,412,216,203)
		if icons[i] in D.items:tip(icon,info(icons[i]))
		label(names[i],x+45,622,691,153,34,CREAM if ok or selected14 else LOW,1,true,true)
		var price:int=ev.prices[i]
		var txt:=t("take") if not price else t("buy")+"   /   "+str(price)
		if ev.done:txt="✓   "+t("saved14") if selected14 else t("notPicked")
		elif not ok:
			txt=t("no14")
			if price>s.chips:txt=t("lost14")+"   /   "+str(price)
			elif name14=="dealer14" and (i==1 or ev.rid):txt=t("space14")
		else:txt=str(i+1)+"   ·   "+txt
		button(txt,x,820,781,82,"action",i,col,ok,32)
	button(t("pause"),162,950,297,74,"pause")
	button(t("next" if s.rooms else "out")+"    ›    Enter",1155,950,603,74,"advance",0,MINT)

const Places=Run.Rooms

func room_key19(code:int)->bool:
	if s.free not in Places.PLACES19 or s.free=="grandforge":return false
	if code==KEY_J and Places.can_visit19(s):
		dispatch("visit19")
		return true
	if code in [KEY_ENTER,KEY_KP_ENTER]:
		if get_viewport().gui_get_focus_owner():return false
		dispatch("advance")
		return true
	if code in [KEY_LEFT,KEY_RIGHT] and not s.event.done:
		var step:=1 if code==KEY_RIGHT else -1
		if s.free=="alchemist19":dispatch("di",posmod(di+step,5))
		elif s.free=="casino19":
			var all:Array=[0]+s.active+s.reserve
			var next_stake:int=all[posmod(all.find(sacrifice)+step,all.size())]
			dispatch("sac",next_stake if next_stake else sacrifice)
		return true
	if code<KEY_1 or code>KEY_3:return false
	var pick:=code-KEY_1
	if Places.allowed19(s,pick,di,sacrifice):
		dispatch("wave19" if s.free=="arena19" else "action",pick)
	return true

func special_room19()->void:
	var ev:Dictionary=s.event
	header(t(s.free),false,true)
	panel(127,149,1666,187,DIM,TEAL,25,7)
	pic(s.free,151,154,177,177)
	label(t(s.free+"info"),372,161,1352,112,32,CREAM,0,true,true)
	label(t("stage")+"  %02d"%s.stage+"      /      "+t("bolts")+"  %d / 3"%s.bolts+"      /      "+t("active")+"  %d / %d"%[s.active.size(),M.capacity(s)],372,273,1317,48,25,SUN,0)
	match s.free:
		"alchemist19":
			if ev.done:di=ev.die
			label(t("chooseDie19") if not ev.done else t("done")+"   ✓   "+t("die")+"  "+str(di+1),143,364,454,74,31,MINT)
			row_dice(660,358,112,not ev.done)
			for i in 3:
				var x:=127+i*565
				var key:="m"+str(ev.options[i])
				panel(x,501,536,282,PANEL,SUN if ev.pick==i else TEAL,24)
				tip(pic(key,x+40,518,123,123),info(key))
				label(item(key),x+174,538,335,72,35,CREAM,0)
				label(item(key,"desc"),x+36,647,464,116,29,LOW,1,true,true)
				place_choice19(x,536,i,t("transmute19")+"    −2")
		"casino19":casino_page19()
		"cursed19":
			panel(302,386,1316,397,PANEL,RED,22)
			if ev.offer:
				var key:="r"+str(ev.offer)
				tip(pic(key,349,450,263,263),info(key))
				label(item(key),662,408,897,91,46,SUN,0)
				label(item(key,"desc"),662,502,889,126,31,CREAM,0,true,true)
				label(t("cursebolt19" if s.mode==3 else "curseprice19"),662,644,911,102,28,RED,0,true,true)
			else:label(t("decline19"),444,505,1032,111,41,LOW)
			place_choice19(527,866,0,t("take"))
		"seer19":
			if ev.lane<0:label(t("decline19"),540,514,840,113,36,LOW)
			else:
				var title:=t("dest19")+"   %02d     /     "%(s.stage+1)+t("lane19")+"   "+str(ev.lane+1)
				label(title+"     ·     "+t(ev.old_room),134,369,1652,64,33,SUN)
				for i in 2:
					var x:=253+i*728
					var alt:String=["grandforge","treasury"][i]
					panel(x,466,686,311,PANEL,SUN if ev.pick==i else TEAL,26)
					pic(alt,x+241,477,205,202)
					label(t(alt),x+25,680,636,76,39,CREAM)
					place_choice19(x,686,i,t("swap14")+"   −2")
		"arena19":
			for i in 3:
				var x:=127+i*565
				var tone:=MINT if i==ev.wave and not ev.done else LOW
				panel(x,368,536,351,PANEL,tone if i==ev.wave and not ev.done else TEAL,26)
				pic(Places.ENEMIES19[i],x+183,419,170,170)
				label(t("waveName19")+"  "+str(i+1)+"   /   "+t(Places.ENEMIES19[i]),x+16,375,504,50,29,tone)
				var hp:=Places.wave_target19(s,i)
				label(t("hp8")+"  "+form(hp),x+25,591,486,54,30,CREAM)
				label(t("fee19")+"  "+str(Places.FEES19[i])+"    /    "+t("payout19")+"  +"+str(Places.PRIZES19[i]),x+16,647,504,51,28,SUN)
			label(t("waveTotal19")+"   +"+str(ev.total),302,728,1316,64,30,CREAM)
			if ev.done:label(t("done" if ev.win else "waveOver19"),471,801,978,83,40,MINT if ev.win else RED)
			else:button("1    "+t("waveStart19")+"    ›",622,801,676,83,"wave19",0,SUN,Places.allowed19(s,0),33)
	button(t("pause"),127,944,303,79,"pause")
	button(t("dice"),455,944,323,79,"dice")
	if Places.can_visit19(s):
		button("J   "+t("shop")+"   −"+str(Places.SHOP_FEE19),799,944,331,79,"visit19",0,SUN,s.chips>=Places.SHOP_FEE19,26)
	button(t("waveStop19" if s.free=="arena19" else "next")+"     ›     Enter",1150,944,643,79,"advance",0,MINT)

func place_choice19(x:int,w:int,i:int,caption:String)->void:
	var valid:=Places.allowed19(s,i,di,sacrifice)
	if s.event.done:
		label("✓    "+t("done") if s.event.pick==i else t("notPicked"),x,801,w,83,32,MINT if s.event.pick==i else LOW)
	else:
		var text19:=str(i+1)+"   ·   "+caption
		if not valid:
			match s.free:
				"alchemist19":text19=t("needsCoins19" if s.chips<2 else "sameMat19")
				"casino19":text19=t("stakeLocked19" if sacrifice else "needsCoins19")
				"seer19":text19=t("needsCoins19")
				"cursed19":
					if not s.event.offer:text19=t("decline19")
					elif s.debt:text19=t("debt19")
					elif s.mode==3 and s.bolts>=2:text19=t("curseFull19")
					else:text19=t("noSpace19")
		button(text19,x,801,w,83,"action",i,SUN,valid,30)

func casino_page19()->void:
	var ev:Dictionary=s.event
	if ev.done:
		panel(192,390,1536,453,PANEL,MINT if ev.win else RED,24)
		pic("d"+str(ev.roll),326,460,293,293)
		label(t("winCasino19" if ev.win else "loseCasino19"),687,470,964,113,52,CREAM)
		label("+"+str(ev.gain) if ev.win else (item("r"+str(ev.loss)) if ev.loss else "−4"),687,603,964,105,47,MINT if ev.win else RED)
		return
	var all:Array=[0]+s.active+s.reserve
	var gap:=mini(153,int(1614./all.size()))
	for i in all.size():
		var x:=960+(i*gap)-int((all.size()*gap)/2.)
		var rid:int=all[i]
		var key:="r"+str(rid) if rid else "chip"
		var w:=gap-10
		var b:=button("",x,420,w,w,"sac",rid if rid else sacrifice,SUN if sacrifice==rid else TEAL)
		pic(key,x+9,429,w-18,w-18)
		tip(b,info(key) if rid else t("betChips19"))
	var bet:=item("r"+str(sacrifice)) if sacrifice else t("betChips19")
	label("‹   "+bet+"   ›      /      "+t("payout19")+"  +"+str(Places.stake19(s,sacrifice)),174,604,1572,89,39,SUN)
	label(t("betHint19"),175,694,1570,76,30,LOW)
	for i in 2:place_choice19(293+i*690,643,i,"1 – 3" if not i else "4 – 6")
