extends "res://scripts/ui/dashboard19.gd"

const ForecastPanel26=preload("res://scripts/ui/forecast26.gd")
const Heat=preload("res://scripts/core/heat26.gd")

func confirm26()->void:
	var bet:=page=="wager26"
	panel(0,0,1920,1080,Color("08041bac"),Color.TRANSPARENT,0)
	gilt("plate",468,187,984,706,Color("303137"),BRASS)
	label(t("chance26" if bet else "extend26"),543,224,834,79,43,CREAM)
	if bet:ForecastPanel26.mount(self,true)
	else:
		pic("r144",878,332,164,164)
		label(t("extendHelp26"),572,506,776,127,31,CREAM,1,true,true)
		label(t("tries")+"   %d  →  %d"%[s.tries,s.tries-1],583,644,754,56,35,SUN)
	button("Esc   ·   "+t("cancel26"),559,747,350,83,"back",0,TEAL,true,29)
	button(t("bet26" if bet else "pay26"),930,747,430,83,"accept26",0,SUN,true,31)

func heat_bar26(odds:Dictionary,hit:Dictionary)->void:
	var heat:=Heat.value(s)
	var cap:=Heat.limit(s)
	var full:=heat>=cap
	var guard:=Heat.guard_percent(heat)
	if Heat.can_cool(s):
		tip(button(t("cool26"),1521,376,168,47,"cool26",0,MINT,true,21),info("r140"))
	if Heat.can_extend(s):
		tip(button(t("extend26"),1194,810,221,60,"extend26",0,SUN,true,23),info("r144"))
	elif not full and r.can_all_in(false,odds):
		var b:=moon_hit(1194,810,221,60,"wager26",0)
		paint(1194,810,221,60,Color("ac3825"))
		chalk(t("wager26"),1212,811,185,54,34)
		tip(b,t("wagerHelp26"))
	if full:
		paint(544,804,634,72,INK)
		label(t("stop26"),562,809,600,62,27,RED).set_meta("overheat26",true)
	elif not odds and guard:
		label(t("resist26")+"  "+str(guard)+"%",551,811,625,59,23,LILAC)
	var fee:int=r.strike_fee()+hit.get("elements22",{}).get("fee",0)
	var price:=""
	if hit.loss>0:price=t("penalty26")+" −"+form(hit.loss)
	elif hit.cursed or hit.get("elements22",{}).get("dark",false):price=t("hexhit17")
	if fee:price+="   −"+str(fee)+" "+t("chips")
	if price:label(price,1427,806,264,34,21,SUN)
	if not full:
		if odds:
			var hint:=label(t("forecast26"),1427,840 if price else 810,264,34 if price else 60,22,CREAM)
			tip(hint,t("riskhelp"))
		ForecastPanel26.mount(self)
