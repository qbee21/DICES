extends RefCounted

const S=preload("res://scripts/core/scoring.gd")
const C=preload("res://scripts/core/combat.gd")
const P=preload("res://scripts/core/numbers.gd")

static func available(s:Dictionary)->Array:
	var groups:=[]
	if s.rule==7:return groups
	for i in s.values.size():
		var g:=S.family(s.dice[i].trait_id)
		if g and g not in groups:groups.append(g)
	return groups

# The source is a material on the table. The recipient must be free.
static func change(s:Dictionary,group:int,slot:int)->Dictionary:
	if not s.charge19 or slot<0 or slot>=s.values.size() or group not in available(s):return {}
	if (s.held|s.locked)&(1<<slot):return {}
	if s.fight.get("effect","")=="ice17" and s.fight.marked==slot:return {}
	var v:int=s.values[slot]
	match group:
		1:v=v%6+1
		2:
			var counts:=[0,0,0,0,0,0,0]
			for i in s.values.size():
				if i!=slot:counts[s.values[i]]+=1
			v=counts.rfind(counts.max())
		3:v=7-v
		4:v=5
		5:v=1
	if v==s.values[slot]:return {}
	var shadow:=s.duplicate()
	shadow.values=s.values.duplicate()
	shadow.values[slot]=v
	var hand:=S.evaluate(shadow)
	if hand.id<0 or hand.reach<s.risk:return {}
	var total:=P.add(s.defer,P.add(s.temp,hand.score))
	return {"values":shadow.values,"hand":hand,"hit":C.preview(shadow,total,hand)}

static func record(s:Dictionary,hand:Dictionary,damage:float)->void:
	var z:Dictionary=hand.get("resonance",{})
	if z:
		s.stats.res19[z.family]+=1
		s.stats.tiers19[z.count]+=1
	var top:Array=s.stats.top19
	if top.size()>=5 and damage<=top.back().damage:return
	var row:={"stage":s.stage,"hand":hand.id,"values":hand.resolved.duplicate(),"mask":hand.mask,
		"damage":damage,"base":hand.base,"mult":hand.mult,"group":z.get("family",0),"count":z.get("count",0)}
	var at:=0
	while at<top.size() and top[at].damage>=damage:at+=1
	top.insert(at,row)
	if top.size()>5:top.pop_back()
