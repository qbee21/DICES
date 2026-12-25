extends "res://scripts/ui/tactics19.gd"

var replay19:Dictionary={}

func partner19(id:int)->int:
	if id in s.owned:return 0
	var owned:Array=s.active+s.reserve
	for idx in Run.K.SETS.size():
		var pair:Array=Run.K.SETS[idx]
		if id not in pair:continue
		var matched:=true
		for other in pair:
			if id!=other and other not in owned:matched=false
		if matched:return idx+1
	return 0

func group_counts19()->Array:
	var counts:=[0,0,0,0,0,0]
	for die in s.dice:counts[S.family(die.trait_id)]+=1
	return counts

func arsenal19()->void:
	header(t("arsenal19")+"   /   "+t("stage")+" "+str(s.stage),true,false,790)
	label(t("charge19")+"  %d / 1"%s.charge19,1205,46,325,57,31,SUN,2)
	panel(68,146,1018,793,DIM,TEAL,22)
	label(t("res18"),103,164,535,64,39,CREAM,0)
	label(t("rescounts19"),659,174,197,47,24,LOW,2)
	label(t("threshold19"),864,174,184,47,24,SUN,2)
	var counts:=group_counts19()
	for g in range(1,6):
		var y:=245+(g-1)*133
		var count:int=counts[g]
		var col:Color=PAPER[g] if count else LOW
		panel(93,y,968,121,INK,col if count>=2 else TEAL,15)
		pic("m"+str([0,5,8,15,23,24][g]),108,y+15,91,91)
		label(t("fam18"+str(g)),217,y+8,263,47,28,col,0)
		if count>=2:label("×"+form(S.resonance_factor(count)),485,y+8,94,47,24,MINT)
		for j in 5:panel(593+j*49,y+23,39,14,col if j<count else TEAL)
		var gap:int=2-count if count<2 else 1
		label("✓" if count==5 else "+%d"%gap,864,y+6,156,48,29,SUN,2)
		label(t("res19"+str(g)),216,y+49,805,66,23,LOW,0,true,true)
	label(t("muted18") if s.rule==7 else t("sethint19"),107,906,947,29,20,RED if s.rule==7 else LOW,0,true)
	panel(1110,146,739,793,PANEL,TEAL,22)
	label(t("active19"),1146,163,656,65,38,MINT,0)
	var equipped:=D.relics(s)
	var entries:=[]
	for rid in equipped+s.stats.trophies:entries.append("r"+str(rid))
	for j in Run.K.SETS.size():
		if Run.K.has_set(equipped,j):entries.append("y"+str(j+1))
	for i in s.dice.size():
		var d:Dictionary=s.dice[i]
		var x:int=1143+i*137
		button("",x,252,119,115,"inspect",i,TEAL)
		pic("m"+str(d.trait_id) if d.trait_id else "d"+str(i+1),x+10,261,98,98)
		if d.fused:pic("m"+str(d.fused),x+79,326,48,48)
	label(t("itemdetail19"),1141,386,670,58,22,LOW,0,true,true)
	for j in mini(18,entries.size()):
		var x:=1140+j%6*112
		var y:=459+int(j/6.)*118
		var key:String=entries[j]
		panel(x,y,100,103,INK,SUN if key.begins_with("y") else TEAL)
		tip(pic(key,x+6,y+6,88,88),info(key))
	if not entries:label(t("nobonus19"),1160,485,642,113,28,LOW,1,true,true)
	button(t("synergy"),1142,840,303,69,"links",0,TEAL,true,27)
	button(t("dice"),1464,840,349,69,"dice",0,TEAL,true,27)
	label(t("pay19"),81,960,1010,67,25,LOW,0,true,true)
	button(t("analysis19"),1122,958,712,74,"report19",0,MINT,true,30)

func report19(data:Dictionary)->void:
	header(t("analysis19"),true,false,899)
	label(data.key,1151,43,415,63,29,SUN,2)
	var st:Dictionary=data.stats
	var hits:Array=st.get("top19",[])
	var nums:=[st.hands.reduce(func(a,b):return a+b,0),st.get("res19",[]).reduce(func(a,b):return a+b,0),st.get("skills19",[]).reduce(func(a,b):return a+b,0),st.get("forged19",0)]
	for i in 4:
		var x:=72+449*i
		panel(x,153,430,155,PANEL,TEAL)
		label(t(["hcount19","statsres19","spells19","forges19"][i]),x+20,169,390,42,26,LOW)
		label(str(nums[i]) if not i or st.has("top19") else "—",x+20,212,390,75,46,MINT)
	label(t("top19"),76,325,900,60,35,SUN,0)
	if not hits:label(t("noattack19" if st.has("top19") else "nocount19"),128,458,1657,243,38,LOW)
	for i in hits.size():
		var h:Dictionary=hits[i]
		var y:int=403+i*118
		panel(72,y,1776,104,DIM,SUN if not i else TEAL,16)
		label("%02d"%(i+1),89,y,89,101,32,SUN if not i else LOW)
		label(t("stage")+"  "+str(h.stage),189,y+5,340,43,23,LOW,0)
		label(t("h"+str(h.hand)),189,y+45,340,47,29,CREAM,0)
		for j in h.values.size():
			var die:=pic("d"+str(h.values[j]),555+j*88,y+15,75,75)
			if not h.mask&(1<<j):die.modulate=Color(.42,.52,.52)
		var tint:Color=PAPER[h.group] if h.group else LOW
		label(form(h.base)+"   ×   "+form(h.mult),1000,y+6,441,52,30,CREAM)
		label(t("fam18"+str(h.group))+"  ×"+form(S.resonance_factor(h.count)) if h.group else "—",1000,y+56,441,37,23,tint)
		label(form(h.damage) if h.damage else t("absorbed19"),1460,y,344,104,42 if h.damage else 26,MINT if h.damage else LOW,2)

func confirm_replace19(run_key:String,details:String,replay:bool)->void:
	var action:=t("replay19" if replay else "start")
	header(action)
	panel(281,226,1358,595,DIM,SUN,28)
	label(t("swap19"),343,276,1234,100,52)
	label(run_key if run_key else t("random"),334,409,1252,100,42,SUN)
	label(details,347,521,1226,76,31,LOW)
	button(t("back"),401,642,523,91,"back")
	if replay:button(action,978,642,523,91,"retry19",true,SUN)
	else:button(action,978,642,523,91,"confirm_start",run_key,SUN)
