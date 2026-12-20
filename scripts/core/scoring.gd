class_name Scoring
extends RefCounted
const Builds=preload("res://scripts/core/builds.gd")
const P = preload("res://scripts/core/numbers.gd")
const D = preload("res://scripts/core/data.gd")

const T=preload("res://scripts/core/trophies.gd")
const G=preload("res://scripts/core/progression.gd")
const K=preload("res://scripts/core/perks.gd")
const F=preload("res://scripts/core/flexible.gd")
const Res19=preload("res://scripts/core/resonance19.gd")

# Indexed by primary modification. Zero is unmodified. Families are craft, metal,
# gem, energy and cosmos. Fused traits still apply their effect independently.
const FAMILIES=D.FAMILIES

static func family(trait_id:int)->int:
	return D.family(trait_id)

static func resonance_factor(count:int)->float:
	return D.balance.resonance[clampi(count,0,5)]

# Resolve each candidate before picking the winning hand. A tie favors the
# lowest permanent slot number, independent of where dice landed.
static func resonance(s:Dictionary,indices:Array)->Dictionary:
	var counts:=[0,0,0,0,0,0]
	var masks:=[0,0,0,0,0,0]
	var best:=0
	for i in indices:
		var group:=family(s.dice[i].trait_id)
		if not group:continue
		counts[group]+=1
		masks[group]|=1<<i
	# Slots in indices are in ascending order in both normal and flexible hands.
	for i in indices:
		var group:=family(s.dice[i].trait_id)
		if counts[group]>counts[best]:best=group
	var count:int=counts[best]
	if count<2:return {}
	return {"family":best,"count":count,"mask":masks[best],"factor":resonance_factor(count)}

static func flex(s:Dictionary,ids:Array,options:Array,best:Dictionary)->Dictionary:
	F.prepare()
	var state:=s.duplicate()
	state.values=s.values.duplicate()
	var n:int=s.values.size()
	var valid:=0
	var reach:=-1
	var hot:=false
	for mask in range(1,1<<n):
		var indices:=[]
		for i in n:
			if mask & (1<<i):indices.append(i)
		for entry in F.patterns[indices.size()]:
			var id:int=entry[1]
			if id==0 and s.rule==1:continue
			if id==5 and entry[2] and s.path[5]!=1:continue
			var ok:=true
			for i in indices.size():
				if not options[indices[i]] & (1<<entry[0][i]):
					ok=false
					break
			if not ok:continue
			valid|=mask
			if mask & ~s.locked:reach=maxi(reach,4 if indices.size()==n else (3 if id>=4 else maxi(0,id-1)))
			if indices.size()==n:hot=true
			var counts:=[0,0,0,0,0,0,0]
			for i in indices.size():
				state.values[indices[i]]=entry[0][i]
				counts[entry[0][i]]+=1
			var result:=calculate(state,id,indices,counts,ids)
			if result.score>best.score or (result.score==best.score and id>best.id):
				best=result
				best.mask=mask
				best.resolved=s.values.duplicate()
				for i in indices:best.resolved[i]=state.values[i]
	best.reach=reach
	best.hot=hot
	best.valid=valid
	return best

# Only legal subsets are scored. A new die may contribute to a weaker
# hand and save a reroll even if the best hand uses only locked dice.
static func evaluate(s: Dictionary) -> Dictionary:
	var best := {"id":-1,"score":0.0,"base":0.0,"mult":0.0,"mask":0,"valid":0,"hot":false,"log":[]}
	var ids := D.relics(s)
	var options:=F.choices(s,ids)
	if options:return flex(s,ids,options,best)
	var n: int = s.values.size()
	var valid := 0
	var reach := -1
	var hot := false
	for mask in range(1,1<<n):
		var result:=score_mask(s,ids,mask)
		if not result:continue
		valid |= mask
		var id:int=result.id
		var full:=mask==(1<<n)-1
		if mask & ~s.locked:
			var grade:=4 if full else (3 if id>=4 else maxi(0,id-1))
			reach=maxi(grade,reach)
		if full:hot=true
		if result.score>best.score or (result.score==best.score and id>best.id):
			best=result
	best.resolved=s.values.duplicate()
	best.reach=reach
	best.valid=valid
	best.hot=hot
	return best

static func score_mask(s:Dictionary,ids:Array,mask:int)->Dictionary:
	var counts := [0,0,0,0,0,0,0]
	var indices := []
	var same := 0
	var unique := 0
	for i in s.values.size():
		if mask & (1<<i):
			var v: int = s.values[i]
			counts[v]+=1
			if counts[v]==1: unique+=1
			same=maxi(same,counts[v])
			indices.append(i)
	var id := -1
	match indices.size():
		1:
			if counts[1] and s.rule!=1: id=0
			elif counts[5]: id=1
		2:
			if same==2: id=2
		3:
			if same==3: id=4
		4:
			if same==4: id=7
			elif unique==2 and same==2: id=3
		5:
			if same==5: id=8
			elif unique==2 and same==3: id=6
			elif unique==5 and (counts[1]==0 or counts[6]==0 or s.path[5]==1): id=5
	if id<0:return {}
	var result:=calculate(s,id,indices,counts,ids)
	result.mask=mask
	return result

# Reveal complete groups on the faces the player actually sees. Never reroll a
# wildcard for a secondary hand or enumerate sub-pairs of a triple or a four.
static func reveal_hands(s:Dictionary,best:Dictionary)->Array:
	if best.get("id",-1)<0:return []
	if best.id==5:return [best]
	var state:=s.duplicate()
	state.values=best.resolved
	var ids:=D.relics(s)
	var groups:={}
	for i in state.values.size():
		var v:int=state.values[i]
		groups[v]=groups.get(v,0)|(1<<i)
	var hands:=[]
	var combined:=0
	var masks:=groups.values()
	for mask in masks:
		if (mask & (mask-1))!=0:combined|=mask
	# Two pairs and full houses also have a score as a whole. A heavily
	# upgraded component can beat it, so always use the real winner last.
	if groups.size()==5:combined=31
	if combined and combined not in masks:masks.append(combined)
	for mask in masks:
		if mask==best.mask:continue
		var hand:=score_mask(state,ids,mask)
		if hand:hands.append(hand)
	hands.append(best)
	return hands

static func combo(s: Dictionary,id: int, value: int=0) -> Array:
	var row: Array = D.balance.combos[id]
	var base: float = D.balance.special.get(str(value),row[0]) if id==8 else row[0]
	var steps: int=s.levels[id]-1
	base+=row[2]*steps
	if s.rule==9 and s.limit==id: base*=0.5
	return [base,row[1]+steps*row[3]]

static func apply_effect(key: String, ctx: Dictionary, sums: Array, trace: Array) -> void:
	for e in D.effects(key):
		var k: int=ctx.get(e[2],0)
		if not k: continue
		var i: int=["b","m","x","y"].find(e[0])
		var amount: float=e[1]*k if i<2 else P.power(e[1],k)
		if i<2: sums[i]+=amount
		else: sums[i]=P.mul(sums[i],amount)
		trace.append([key,i,amount])

static func calculate(s: Dictionary,id: int,indices: Array,counts: Array,ids: Array) -> Dictionary:
	var n := indices.size()
	var level: int=s.levels[id]
	var c := combo(s,id,s.values[indices[0]])
	if 59 in ids:c.reverse()
	var extra := [0.0,0.0,1.0,1.0]
	var rel := [0.0,0.0,1.0,1.0]
	var trace := []
	var pips:=[0,0,0,0,0]
	var face_base := 0.0
	var face_mult := 0.0
	var upgrades := 0.0
	var blank:=0
	var face_extra:=0.0
	var distinct := {}
	var fire:=0
	var etched:=0
	var cursed:=false
	var active := 0
	var cosmic:=[]
	var edited := 0
	var ctx := {"always":1,"c"+str(id):1,"n":n,"level":level,"series":s.series,"hot":s.hot,"tries":s.tries,
		"last":int(s.tries==1),"all":int(n==5),"ones":counts[1],"fives":counts[5],"one":mini(counts[1],1),
		"six":mini(counts[6],1),"pair":int(id in [2,3]),"large":int(id>=7),"counter":s.counter,
		"others":n-1,"gravity":mini(level-1,D.balance.gravity_cap)}
	for i in indices:
		var d: Dictionary=s.dice[i]
		var f: int=s.faces[i]
		var v: int=s.values[i]
		var b: float=d.points+d.bonus[f]+s.cost[v]
		var m: float=d.mult[f]+s.plus[v]
		var etch:int=d.etch[f]
		if v==6 or (s.rule!=7 and d.trait_id==23):fire+=1
		if etch:etched+=1
		if etch==11:cursed=true
		pips[i]=(v if etch!=9 else 0)+b+(25 if etch==10 else 0)
		if etch!=9:
			face_base+=v
			face_extra+=d.bonus[f]+s.cost[v]+(25 if etch==10 else 0)
		else:blank+=1
		match etch:
			2:m+=3
			6:extra[2]*=2
			10:upgrades+=25
			11:extra[2]*=3
		upgrades+=b
		face_mult+=m
		if D.edited(d): edited+=1
		if s.rule==7 or not d.trait_id: continue
		active+=1
		distinct[d.trait_id]=true
		ctx.value=v
		ctx.other=counts[v]-1
		ctx.even=1-v%2
		ctx.odd=v%2
		ctx.single=int(v==1 or v==5)
		if d.trait_id==19:
			extra[0]+=v+b
			extra[1]+=m
			trace.append(["m19",0,v+b])
		if d.trait_id==25: extra[0]+=d.growth
		if family(d.trait_id)==Res19.Group.COSMOS:cosmic.append(i)
		apply_effect("m"+str(d.trait_id),ctx,extra,trace)
		if d.fused:apply_effect("m"+str(d.fused),ctx,extra,trace)
	# Three matching slots already constitute a majority of the five-die tray.
	# Only primary space modifiers repeat. Their conditions use gravity/others.
	if cosmic.size()>=3:
		for slot in (5 if cosmic.size()==5 else 1):
			var source:Dictionary=s.dice[cosmic[slot]]
			if source.trait_id==25:extra[0]+=source.growth
			apply_effect("m"+str(source.trait_id),ctx,extra,trace)
	if s.fight.get("energy_bonus",0) and s.series>0:
		face_mult+=s.fight.energy_bonus
		trace.append(["z4",1,s.fight.energy_bonus])
	ctx.even=counts[2]+counts[4]+counts[6]
	ctx.odd=n-ctx.even
	if blank:upgrades+=face_extra*(pow(2,blank)-1)
	if K.has_set(ids,0) and counts[1] and s.series:
		rel[1]+=4*counts[1]*s.series
		trace.append(["y1",1,4*counts[1]*s.series])
	ctx.full=int(active==n)
	ctx.prism=int(n>=3 and distinct.size()==n)
	ctx.edited=edited
	if id==6 and s.path[id]==1:
		ctx.c2=1
		ctx.c4=1
		ctx.pair=1
	if id==3 and s.path[id]==1:ctx.c2=1
	for rid in ids: apply_effect("r"+str(rid),ctx,rel,trace)
	if 32 in ids:
		extra[0]*=2
		extra[1]*=2
		trace.append(["r32",0,extra[0]/2])
	if 47 in ids:
		upgrades=2*upgrades+extra[0]
		trace.append(["r47",0,(upgrades+extra[0])/2])
	if 50 in ids:
		var factor: float=1.0+0.2*s.infinity
		rel[2]=P.mul(rel[2],factor)
		trace.append(["r50",2,factor])
	if 63 in ids and id==5:
		rel[2]*=1.5
		trace.append(["r63",2,1.5])
	if 64 in ids and s.series>=2:
		rel[1]+=6
		trace.append(["r64",1,6])
	if 65 in ids and id>=7:
		rel[2]*=1.5
		trace.append(["r65",2,1.5])
	if ids and (ids.back()>=78 or s.ranks):Builds.score(s,id,ids,rel,trace,fire,cursed,counts,etched,indices)
	if s.stats.trophies:T.score(s,id,rel,trace)
	var bonuses:=G.evolve_score(s,id,counts,indices)
	extra[0]+=bonuses[0]
	extra[1]+=bonuses[1]
	extra[2]=P.mul(extra[2],bonuses[2])
	extra[3]*=bonuses[3]
	var base := P.mul(c[0]+face_base+upgrades+extra[0]+rel[0],extra[3])
	var mult := P.mul(c[1]+s.streak+s.carry+face_mult+extra[1]+rel[1],P.mul(extra[2],rel[2]))
	if s.blessed in ids:
		mult=P.mul(mult,1.5)
		trace.append(["r"+str(s.blessed),2,1.5])
	mult=P.mul(mult,K.extra(s,ids,counts,trace))
	if s.doubles:mult=P.mul(mult,P.power(2.0,s.doubles))
	var hand:={"id":id,"base":base,"log":trace,"pips":pips}
	if active>=2:
		var bonus:=resonance(s,indices)
		if bonus:
			if bonus.family==Res19.Group.GEM and bonus.count>=3:
				var boost:=2. if bonus.count==5 else 1.25
				hand.base=P.mul(base,boost)
				trace.append(["z3",3,boost])
			mult=P.mul(mult,bonus.factor)
			trace.append(["z"+str(bonus.family),2,bonus.factor])
			hand.resonance=bonus
	hand.mult=mult
	hand.score=floor(P.mul(hand.base,mult)+0.0000001)
	return hand
