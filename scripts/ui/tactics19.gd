extends "res://scripts/ui/inspection.gd"

const Forge=Run.Forge19
var op19:=0
var offer19:=0
var focus19:=0
var target19:=-1

func smith19()->bool:
	return page=="room" and s.free in ["forge","grandforge"] and not s.event.done

func default_forge19()->void:
	op19=1
	offer19=0
	for i in 5:
		if s.dice[i].trait_id and not s.dice[i].fused:
			di=i
			op19=0
			if s.dice[i].trait_id==s.event.bonus:offer19=1
			break

func forge_page19()->void:
	header(t(s.free),false,true,825)
	panel(1194,41,344,66,DIM,RIM)
	tip(label(t("one19"),1206,44,320,60,24,SUN),t("smithhelp19"))
	for op in 4:
		button(t("forgeOp"+str(op)),72+449*op,156,429,77,"smith19",op,SUN if op19==op else TEAL,true,32)
	var options:=Forge.options(s,op19)
	offer19=clampi(offer19,0,options.size()-1)
	var after:=Forge.compare(s,op19,di,fi,offer19)
	var state:Dictionary=after if after else s
	var die:Dictionary=state.dice[di]
	var accent:Color=PAPER[S.family(die.trait_id)]
	panel(210,265,388,58,DIM,RIM,17,5)
	label((t("result19") if after else t("die"))+"   /   %02d"%(di+1),222,266,364,54,27,accent)
	var side:int=fi if op19 in [2,3] else 0
	if prefs.tray3d:
		var model:=Lens.new()
		put(model,178,315,454,416)
		model.setup(die,Preview.sides(state,di),prefs.materials,not prefs.reduced and prefs.speed!=2,prefs.reflections,side,accent,1.,true)
	else:
		pic("d"+str(die.faces[side]),270,391,268,268)
	panel(714,259,1134,602,DIM,TEAL,24,7)
	label(t("forgeHelp"+str(op19)),747,273,1064,75,27,CREAM,0,true,true)
	row_dice(749,361,83)
	if op19 in [2,3]:
		for i in 6:
			var x:=1267+i*91
			button("",x,368,80,80,"fi",i,SUN if fi==i else TEAL)
			pic("d"+str(s.dice[di].faces[i]),x+8,376,64,64)
			var mark:int=s.dice[di].etch[i]
			if mark:pic("f"+str(mark),x+54,363,33,33)
	else:
		label(t("detail18")+"   /   "+str(s.dice[di].faces),1260,375,535,64,30,LOW)
	var width:=1079./options.size()
	for i in options.size():
		var x:=747+i*width
		var id:int=options[i]
		var key:=("f" if op19==2 else "m")+str(id)
		var active:=offer19==i
		var b:=button("",x,474,width-13,185,"option19",i,TEAL)
		b.add_theme_stylebox_override("normal",brush(PANEL if active else INK,SUN if active else Color.TRANSPARENT))
		pic(["m"+str(maxi(1,s.dice[di].fused)),"etch","body"][i] if op19==3 else key,x+width*.5-61,484,108,108)
		var title:=t("clean19"+str(i)) if op19==3 else item(key)
		label(title,x+6,592,width-24,59,25,SUN if active else CREAM)
	var help:=t("forgeBlock19")
	if after:
		if op19==3:
			var current:Dictionary=s.dice[di]
			var prop:=["m"+str(current.fused),"f"+str(current.etch[fi]),"m"+str(current.trait_id)]
			help=t("remove19")+"   /   "+item(prop[offer19])
		else:help=item(("f" if op19==2 else "m")+str(options[offer19]),"desc")
	elif op19==0 and (not s.dice[di].trait_id or s.dice[di].fused):help=t("fusehint19")
	var trait_name:=t("fam18"+str(S.family(die.trait_id)))
	if die.fused:trait_name="+  "+item("m"+str(die.fused))
	elif die.etch[side]:trait_name=item("f"+str(die.etch[side]))
	label(display_name18(die),749,675,582,57,38,accent,0)
	label(trait_name,1342,679,469,50,25,SUN,2)
	label(help,749,733,1054,110,29,CREAM if after else RED,0,true,true)
	button(t("pause"),72,893,242,92,"pause")
	button(t("dice"),335,893,318,92,"dice")
	button(t("compare18"),708,893,384,92,"preview18",0,TEAL,not after.is_empty())
	button(t("confirm19"),1113,893,361,92,"action",0,SUN,not after.is_empty())
	button(t("next")+"   ›",1494,893,354,92,"advance",0,MINT)

func choose_power19(group:int)->void:
	focus19=group
	target19=-1
	var best:=-1.
	for i in s.values.size():
		var preview:=r.power_preview(group,i)
		if preview and preview.hit.bank>best:
			target19=i
			best=preview.hit.bank

func powers_page19()->void:
	header(t("power19"),true,false,850)
	label(t("charge19")+"   %d / 1"%s.charge19,1235,40,320,66,33,SUN,2)
	panel(72,146,1776,115,DIM,TEAL)
	label(t("pay19") if s.charge19 else t("nocharge19"),109,155,1679,95,31,CREAM,0,true,true)
	var groups:=Run.Actions19.available(s)
	for i in 5:
		var g:=i+1
		var x:=72+358*i
		var owned:=g in groups
		var col:Color=PAPER[g] if owned else TEAL
		var b:=button("",x,285,342,229,"family19",g,TEAL,owned)
		b.add_theme_stylebox_override("normal",brush(PANEL if g==focus19 else INK,col if g==focus19 else Color.TRANSPARENT))
		var id:int=[1,3,7,23,24][i]
		for die in s.dice:
			if S.family(die.trait_id)==g:
				id=die.trait_id
				break
		pic("m"+str(id),x+116,304,110,110).modulate=Color.WHITE if owned else Color(.36,.43,.45)
		label(t("pname19"+str(g)),x+8,408,326,51,31,col if owned else LOW)
		label(t("fam18"+str(g)),x+8,462,326,35,22,LOW)
		tip(b,t("power19"+str(g)))
	var accent:Color=PAPER[focus19]
	panel(72,538,1776,327,DIM,accent,21)
	label(t("power19"+str(focus19)),103,550,1707,67,28,accent,0,true,true)
	for i in s.values.size():
		var x:int=105+i*169
		var change:=r.power_preview(focus19,i)
		var b:=button("",x,632,150,180,"target19",i,SUN if i==target19 else TEAL,not change.is_empty())
		pic("d"+str(s.values[i]),x+26,649,99,99)
		label(str(i+1),x+6,635,31,35,22,INK if i==target19 else LOW)
		label("›  "+str(change.values[i]) if change else "—",x+5,750,139,52,30,INK if i==target19 else CREAM)
		b.set_meta("power_slot",i)
	var proposal:=r.power_preview(focus19,target19)
	if proposal:
		label(t("h"+str(r.preview.id))+"    ›    "+t("h"+str(proposal.hand.id)),995,634,802,60,35,CREAM)
		label(t("dam8")+"    "+form(r.forecast().net)+"    ›    "+form(proposal.hit.net),995,698,802,66,42,SUN)
		label(t("powerhint19"),993,775,800,73,23,LOW,1,true,true)
	else:label(t("invalid19") if s.charge19 else t("used19"),993,645,795,157,30,LOW,1,true,true)
	label(t("select19"),78,910,1151,78,25,LOW,0)
	button("Enter   ·   "+t("confirm19"),1250,900,598,94,"cast19",0,SUN,not proposal.is_empty(),32)
