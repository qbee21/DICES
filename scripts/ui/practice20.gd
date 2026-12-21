extends "res://scripts/ui/juice.gd"

const Drills=preload("res://scripts/core/drills20.gd")
const SKILLS20=["pin20","aim20","deal20","aim20","chain20","aim20","turn20","deal20","chain20"]
var lesson20:=0
var completed20:Dictionary={}
var clue20:=false
var last20:Dictionary={}

func open_lesson20(i:int)->void:
	lesson20=posmod(i,Drills.ROSTER.size())
	clue20=false
	last20={}
	r=Drills.deal(lesson20)
	s=r.s
	page="practice20"

func name20(art:String)->String:
	return t("thief20" if art=="pack" else art)

func drills20()->void:
	header(t("drills20"))
	panel(68,134,1780,67,DIM,RIM)
	label(t("oneHit20"),82,143,1470,50,29,CREAM,0,true)
	label("%d / %d"%[completed20.size(),Drills.ROSTER.size()],1575,132,260,65,41,MINT,2)
	for i in Drills.ROSTER.size():
		var art:String=Drills.ROSTER[i]
		var x:=82+(i%3)*593
		var y:=221+floori(i/3.)*239
		var tone:Color=MINT if completed20.has(i) else [SUN,BLUE,Color("d4adff")][floori(i/3.)]
		var tile:=button("",x,y,568,214,"lesson20",i)
		tile.add_theme_stylebox_override("normal",skin(DIM,tone if i in completed20 else TEAL,22,7))
		tile.add_theme_stylebox_override("hover",skin(PANEL,tone,22,7))
		panel(x+21,y+19,57,44,tone,Color.TRANSPARENT,12)
		label(str(i+1),x+21,y+19,57,44,28,INK)
		label(t(SKILLS20[i]).to_upper(),x+95,y+17,361,47,22,tone,0)
		label("✓" if i in completed20 else "›",x+488,y+13,60,55,34,tone)
		route_portrait(art,Vector2(x+77,y+135),110)
		label(name20(art),x+150,y+64,396,54,30,CREAM,0)
		label(t("goal"+art),x+150,y+119,391,79,22,LOW,0,true,true)
	label(t("perfect20") if completed20.size()==Drills.ROSTER.size() else t("session20"),84,952,1745,74,26,MINT if completed20.size()==Drills.ROSTER.size() else LOW,1,true)

func practice20()->void:
	var art:String=s.route.art
	var squad:bool=s.route.type=="pack"
	var hit:=r.forecast()
	var color:=MINT if lesson20 in completed20 else SUN
	panel(38,32,394,1010,DIM,TEAL,26,10)
	label(t("drills20").to_upper(),63,52,345,48,29,color)
	panel(65,118,340,125,INK,TEAL)
	route_portrait(art,Vector2(132,178),99)
	label(t("lesson20")+"   %d / %d"%[lesson20+1,Drills.ROSTER.size()],194,131,197,47,22,LOW,0)
	label(t(SKILLS20[lesson20]),194,176,199,50,25,CREAM,0)
	panel(61,282,348,192,INK)
	label(t("dam8").to_upper(),85,299,296,33,21,LOW,0)
	label(form(hit.damage),84,332,298,66,49,MINT,0)
	label(t("shield8")+"   +"+form(hit.block),83,415,300,42,24,BLUE,0)
	button("H    "+t("clue20"),65,503,340,65,"clue20",0,SUN if clue20 else TEAL,true,26)
	if clue20:label(t("help"+art),74,588,320,246,28,CREAM,0,true,true)
	else:
		var goals:=Drills.objectives(art,hit)
		label(t("forecast20").to_upper(),71,595,325,41,23,LOW,0)
		var y:=647
		for goal in goals:
			var tone:=MINT if goals[goal] else SUN
			panel(67,y,336,55,INK)
			label("✓" if goals[goal] else "–",72,y,47,55,27,tone)
			label(t(goal),122,y,267,55,23,tone,0)
			y+=64
	button("R    "+t("retry20"),65,859,340,66,"lesson20",lesson20,TEAL,true,26)
	button("Esc    "+t("drills20"),65,944,340,66,"back",0,TEAL,true,26)
	label(t("lesson20").to_upper()+"   %02d"%(lesson20+1)+("   ✓" if lesson20 in completed20 else ""),493,53,233,67,28,color,0)
	panel(737,43,4,87,TEAL)
	label(t("goal"+art),774,31,1050,108,36,CREAM,0,false,true)
	arena(hit)
	table_surface()
	label(t("h"+str(r.preview.id))+"    +"+form(r.preview.score),501,344,510,47,27,MINT,0)
	label(t("safe")+"    +"+form(s.defer),1080,345,739,46,24,LOW,2)
	table_dice(true,true,true)
	var guide:="targets20" if squad else ("trade20" if r.can_exchange() else "spent20")
	label(t(guide),485,800,1350,45,25,CREAM,1,true)
	button("‹",486,865,82,82,"lesson20",lesson20-1,TEAL,true,38)
	button(t("next")+"   ›",584,865,323,82,"lesson20",lesson20+1,MINT if lesson20 in completed20 else TEAL,true,29)
	button("Enter     "+t("hit8")+"     "+form(hit.damage),926,865,916,82,"bank",0,SUN,true,35)
	if last20:
		var won:=Drills.solved(art,last20)
		var status:=t("solved20" if won else "almost20")
		var stats:=t("recent20")+"    "+form(last20.damage)+"     /     "+t("shield8")+"    "+form(last20.block)
		if last20.effect:stats+="    /    "+t(last20.effect)
		if last20.tax:stats+="    /    −"+str(last20.tax)+" "+t("steal8")
		if last20.heal:stats+="    /    "+t("healing9")+"  +"+form(last20.heal)
		if last20.bounty:stats+="    /    +"+str(last20.bounty)+" "+t("chips")
		label(status,490,963,410,67,28,MINT if won else RED,0)
		label(stats,915,963,921,67,25,CREAM,2)
	else:label(t("controls20"),486,963,1353,67,24,LOW,1,true)

func practice_key20(code:int)->bool:
	if page=="drills20":
		if code<KEY_1 or code>KEY_9:return false
		dispatch("lesson20",code-KEY_1)
	elif code in [KEY_ENTER,KEY_KP_ENTER]:dispatch("bank")
	elif code==KEY_H:dispatch("clue20")
	elif code==KEY_R:dispatch("lesson20",lesson20)
	elif code in [KEY_LEFT,KEY_RIGHT]:dispatch("lesson20",lesson20+(-1 if code==KEY_LEFT else 1))
	elif code>=KEY_1 and code<=KEY_5:dispatch("trade20",code-KEY_1)
	elif code in [KEY_Q,KEY_E] and s.route.type=="pack":dispatch("tactic",["target",1-s.fight.pick])
	elif code in [KEY_Z,KEY_X,KEY_V] and s.route.type=="boss":
		dispatch("tactic",["flip" if s.fight.turn%2 else "pin",[KEY_Z,KEY_X,KEY_V].find(code)])
	else:return false
	return true
