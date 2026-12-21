extends RefCounted

const P=preload("res://scripts/core/numbers.gd")
const NAMES=["ember22","frost22","storm22","venom22","shade22","mint22"]
const PAIRS={"ember22+frost22":"shock22","storm22+venom22":"spread22","shade22+mint22":"tribute22"}
const MAX_SERIES=5

static func equip(s:Dictionary,items:Array)->bool:
	if s.mode==1 or s.phase!="map" or s.stage!=1 or s.has("elements22") or items.size()>2:return false
	var chosen:Array=[]
	for id in NAMES:
		if id in items:chosen.append(id)
	if chosen.size()!=items.size():return false
	s.elements22=chosen
	return true

static func link(items:Array)->String:
	for key in PAIRS:
		var pair:=String(key).split("+")
		if pair[0] in items and pair[1] in items:return PAIRS[key]
	return ""

# The same modifier drives forecasting, actual damage and the adaptation probe.
static func plan(s:Dictionary,ids:Array)->Dictionary:
	var items:Array=s.get("elements22",[])
	var series:=mini(s.series,MAX_SERIES)
	var pair:=link(items)
	var burn:int=s.fight.get("burn22",0)
	var shock:=pair=="shock22" and burn>=2
	var poison:=series*8 if "venom22" in items else 0
	var dark:=series>=2 and "shade22" in items
	var fee:=2 if dark and pair=="tribute22" and s.chips>=(4 if 112 in ids else 2) else 0
	var bonus:=25 if series==MAX_SERIES else 0
	if "ember22" in items:bonus+=50 if shock else 10*burn
	if "mint22" in items:bonus+=mini(20,s.chips)
	if dark:bonus+=45
	if fee:bonus+=25
	var split:=0
	if "storm22" in items:
		if s.fight.hp.size()==2 and s.fight.hp.min()>0:
			split=20+(poison if pair=="spread22" else 0)
		else:bonus+=10
	return {"bonus":bonus+poison,"split":split,"dark":dark,"fee":fee,"shock":shock,"series":series,"link":pair}

static func boost(value:float,percent:int)->float:
	return floorf(P.mul(value,1.+percent*.01)+.000001) if percent else value

static func commit(s:Dictionary,hit:Dictionary)->void:
	var plan22:Dictionary=hit.get("elements22",{})
	if not plan22 or hit.damage<=0 or "ember22" not in s.get("elements22",[]):return
	s.fight.burn22=0 if plan22.shock else mini(3,s.fight.get("burn22",0)+1)
