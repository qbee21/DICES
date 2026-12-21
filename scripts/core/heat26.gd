extends RefCounted

const D=preload("res://scripts/core/data.gd")
const BASE:=8
const MAX_DOUBLES:=2

# Physical rerolls include retries that were rescued. Old saves have only series.
static func rolls(s:Dictionary)->int:
	return maxi(s.get("rerolls26",0),s.series)

static func value(s:Dictionary)->int:
	return maxi(0,rolls(s)-s.get("cooled26",0))

static func limit(s:Dictionary)->int:
	return BASE+2*int(139 in D.relics(s))+int(s.get("valve26",false))+int(s.get("extra26",false))

static func full(s:Dictionary)->bool:
	return value(s)>=limit(s)

static func advance(s:Dictionary)->void:
	s.rerolls26=rolls(s)+1
	if full(s) and 142 in D.relics(s) and not s.fight.get("valve_used26",false):
		s.valve26=true
		s.fight.valve_used26=true

static func can_cool(s:Dictionary)->bool:
	return value(s)>=3 and 140 in D.relics(s) and not s.fight.get("cooled26",false)

static func can_extend(s:Dictionary)->bool:
	return value(s)==limit(s) and s.tries>1 and 144 in D.relics(s) and not s.fight.get("extra26",false)

static func guard_percent(heat:int)->int:
	return clampi(heat-5,0,2)*10

static func bonus(heat:int)->int:
	return 2 if heat in [4,5] else 0
