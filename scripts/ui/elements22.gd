extends "res://scripts/ui/screens.gd"

const Elements=Run.Combat.Elements
const PALETTE22=[Color("ff9763"),Color("88deff"),Color("5ef5da"),Color("b1ed5f"),Color("c592ff"),Color("ffce58")]
var loadout22:Array=[]

func change22(id:String)->void:
	if id.is_empty():loadout22.clear()
	elif id in loadout22:loadout22.erase(id)
	elif id in Elements.NAMES:
		if loadout22.size()==2:loadout22.pop_front()
		loadout22.append(id)

func element_menu22()->void:
	header(t("elementTitle22"))
	label(t("desc22"),90,139,1570,60,30,CREAM,0,true)
	label("%d / 2"%loadout22.size(),1610,135,210,65,41,MINT,2)
	for i in Elements.NAMES.size():
		var id:String=Elements.NAMES[i]
		var tint:Color=PALETTE22[i]
		var x:=90+(i%3)*586
		var y:=226+floori(i/3.)*235
		var picked:=id in loadout22
		var b:=button("",x,y,562,209,"element22",id)
		b.set_meta("element22",id)
		b.add_theme_stylebox_override("normal",brush(DIM.lerp(tint,.13 if picked else 0.),tint if picked else Color.TRANSPARENT))
		b.add_theme_stylebox_override("hover",brush(PANEL,tint))
		pic(id,x+20,y+48,117,117)
		label(t(id),x+153,y+23,310,55,36,tint,0)
		panel(x+485,y+25,48,48,tint if picked else INK,tint if picked else TEAL,13)
		label("✓" if picked else "+",x+485,y+25,48,48,28,INK if picked else LOW)
		label(t(id+"info"),x+156,y+81,378,108,25,CREAM,0,true,true)
	label(t("pair22").to_upper(),90,697,1560,48,24,LOW,0)
	for i in Elements.PAIRS.size():
		var x:=90+i*586
		var pair:String=Elements.PAIRS.keys()[i]
		var key:String=Elements.PAIRS[pair]
		var active:=Elements.link(loadout22)==key
		panel(x,752,562,148,INK,MINT if active else TEAL,17)
		var names:=pair.split("+")
		for j in 2:pic(names[j],x+13+j*56,768,56,56)
		label(t(key),x+139,761,390,56,27,MINT if active else CREAM,0)
		label(t(key+"info"),x+23,820,514,70,21,CREAM if active else LOW,0,true,true)
	button(t("clear22"),90,942,425,78,"element22","",TEAL,not loadout22.is_empty())
	button("Enter   ·   "+t("ready22"),1308,942,516,78,"back",0,MINT)
	label(t("nerveInfo22"),554,920,710,123,24,LOW,1,true,true)
