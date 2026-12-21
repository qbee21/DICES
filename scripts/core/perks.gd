extends RefCounted
const D=preload("res://scripts/core/data.gd")
const P=preload("res://scripts/core/numbers.gd")
const SETS=[[4,15,38],[36,37],[45,50,48],[64,79],[68,80],[67,82],[84,85],[66,86],[89,88],[90,91],
	[94,95],[96,97],[98,99],[100,101],[102,103],[104,105],[106,107],[108,109],[110,111],[112,113],
	[114,115],[116,117],[118,119],[120,121],[122,123],[124,125],[126,127],[128,129],[130,131],[132,133]]

static func init(s:Dictionary)->void:
	s.path=[0,0,0,0,0,0,0,0,0]
	s.mark=-1
	s.frozen={}
	s.joker=-1
	s.pulse=false
	s.wind=false
	s.cheated=false
	s.released=false
	s.twins=false
	s.debt=0
	s.synergies=[]
	s.ranks={}
	s.greed=0
	s.pact=false
	s.shop_start=0
	s.order_taken=false
	s.stats.orders=0
	s.stats.skipped=0
	s.stats.upgrades=0
	s.sleights=0
	s.solo_paid=false
	s.stats.etch=[]
	s.stats.banked=0

static func discover(s:Dictionary)->void:
	var ids:=D.relics(s)
	for i in SETS.size():
		if has_set(ids,i) and i+1 not in s.synergies:s.synergies.append(i+1)

static func has_set(ids:Array,i:int)->bool:
	for rid in SETS[i]:
		if rid not in ids:return false
	return true

static func joker_available(s:Dictionary,again:bool,ids:Array)->bool:
	return 53 in ids and (not again or maxi(s.get("rerolls26",0),s.series)<2)

static func after_roll(s:Dictionary,again:bool,hot:bool)->void:
	var ids:=D.relics(s)
	var raw:Array=s.values.duplicate()
	var free:=[]
	s.pulse=s.wind
	s.wind=false
	for i in raw.size():
		if s.locked & (1<<i):continue
		if not again and i in s.frozen:
			s.faces[i]=s.frozen[i][0]
			s.values[i]=s.frozen[i][1]
			continue
		free.append(i)
		var d:Dictionary=s.dice[i]
		var f:int=s.faces[i]
		match d.etch[f]:
			3:s.values[i]=raw[(i+1)%raw.size()]
			8:d.bonus[f]+=6
	s.frozen={}
	# Only an opening roll can attract a die. The risk table describes rerolls.
	if not again and s.rule!=7 and 114 in ids:
		var anchor:=0
		for i in free:
			if D.family(s.dice[i].trait_id)!=2:continue
			if not anchor:anchor=s.values[i]
			elif D.rand(s,"items",2)==0:s.values[i]=anchor
	if 58 in ids and not s.twins and again and not hot and free:
		for i in raw.size():
			if s.locked&(1<<i):
				for j in range(1,raw.size()):
					var next: int=(i+j)%raw.size()
					if next in free:
						s.values[next]=s.values[i]
						break
				s.twins=true
				break
	s.joker=free[D.rand(s,"items",free.size())] if joker_available(s,again,ids) and free else -1

static func bust(s:Dictionary)->void:
	for d in s.dice:
		for j in 6:
			if d.etch[j]==7:d.bonus[j]+=12
	s.wind=54 in D.relics(s)
	s.frozen={}

static func on_bank(s:Dictionary,p:Dictionary)->Dictionary:
	var chips:=0
	var ids:=D.relics(s)
	for i in s.values.size():
		if not (p.mask&(1<<i)) and i!=s.mark:continue
		var d:Dictionary=s.dice[i]
		var f:int=s.faces[i]
		if i==s.mark or d.etch[f]==4:s.frozen[i]=[f,s.values[i]]
		if not (p.mask&(1<<i)):continue
		match d.etch[f]:
			1:chips+=1
			6:
				if D.rand(s,"items",4)==0:d.etch[f]=0
	if 87 in ids and p.id<=1 and not s.solo_paid:
		chips+=2
		s.solo_paid=true
	if p.id>=7 and 65 in ids:chips+=1
	if p.id==8 and has_set(ids,2):
		for d in s.dice:d.points+=25
	if 102 in ids and p.id in [2,3] and s.round_hands[2]+s.round_hands[3]==0:chips+=2
	if 105 in ids and p.id==5:chips+=3
	s.stats.banked+=1
	return {"chips":chips}

static func extra(s:Dictionary,ids:Array,counts:Array,trace:Array)->float:
	var x:=1.0
	for rid in [54,55,61,62]:
		if rid not in ids:continue
		var active:bool={54:s.pulse,55:s.tries==1,61:s.series==0,62:s.banks==0}[rid]
		if active:
			var amount:int={54:3,55:5,61:3,62:2}[rid]
			trace.append(["r"+str(rid),2,amount])
			x*=amount
	if 66 in ids and counts[5]+counts[1]==1 and counts.max()==1 and counts.count(0)==6:
		trace.append(["r66",2,6 if counts[5] else 5])
		x*=6 if counts[5] else 5
	if 67 in ids:
		var factor:=1.0+0.10*mini(10,int(s.chips/3.0))
		trace.append(["r67",2,factor])
		x*=factor
	if 68 in ids and s.bolts:
		trace.append(["r68",2,1+s.bolts])
		x*=1+s.bolts
	if counts[1] and counts[6] and has_set(ids,1):
		trace.append(["y2",2,3])
		x*=3
	return x
