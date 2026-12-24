extends RefCounted

# Trophies are permanent for a run and separate from market stock and relic capacity.
const SETS={5:[69,70,71],10:[72,73,74],15:[75,76,77]}

static func choices(s:Dictionary)->Array:
	if s.phase!="reward" or s.route.type!="boss" or not SETS.has(s.stage):return []
	for rid in SETS[s.stage]:
		if rid in s.stats.trophies:return []
	return SETS[s.stage].duplicate()

static func claim(s:Dictionary,slot:int)->bool:
	var options:=choices(s)
	if slot<0 or slot>=options.size():return false
	s.stats.trophies.append(options[slot])
	s.stats.used.append(options[slot])
	return true

static func score(s:Dictionary,id:int,indices:Array,rel:Array,trace:Array)->void:
	for rid in s.stats.trophies:
		var col:=2
		var amount:=1.5
		match rid:
			69:
				if id!=5:continue
			70:
				if s.series<2:continue
				col=1
				amount=4.
			71:
				if id not in [4,6,7,8]:continue
				col=0
				amount=25.
			72:
				if s.fight.get("effect","")!="ice17":continue
				if s.fight.marked not in indices and s.fight.get("extra21",-1) not in indices:continue
				col=0
				amount=25.
			75:
				if id not in [3,6]:continue
			76:
				if s.series<3:continue
			77:
				if s.chips>5:continue
			_:continue
		if col==2:rel[2]*=amount
		else:rel[col]+=amount
		trace.append(["r"+str(rid),col,amount])

static func record(s:Dictionary,rid:int)->void:
	s.stats.trophy_hits[rid]=s.stats.trophy_hits.get(rid,0)+1
