extends RefCounted
const D=preload("res://scripts/core/data.gd")
const P=preload("res://scripts/core/numbers.gd")
const UNLOCKS=[-1,0,1,2,3,4,5,6,7,8]
const LIMITS=[5,10]

static func setup(s:Dictionary,kit:int,mode:int)->void:
	s.kit=kit
	s.mode=mode
	s.goal=8 if mode==2 else 20
	s.achieved=[]
	s.mastery=[0,0,0,0,0,0,0,0,0]
	s.stats.contracts=0
	s.stats.max_risk=0
	s.stats.paths=[]
	s.stats.salvage=0
	s.round_hands=[0,0,0,0,0,0,0,0,0]
	s.rebate=false
	s.rescued=false
	s.contract=-1
	s.missions=[]
	s.side={}
	s.lane=-1
	s.blessed=0
	s.stake=false
	s.rooms=[]
	s.market_credit=false
	match kit:
		1:s.chips+=12
		2:s.levels[2]=3
		3:
			for d in s.dice:
				for i in 6:d.faces[i]=1+D.rand(s,"items",6)
		4:
			for d in s.dice:d.faces[1]=1
		5:
			for d in s.dice:d.etch.fill(6)
		6:
			s.active=[51,57]
			s.owned=[51,57]
			s.chips=1
		7:s.slots=7
		8:
			s.levels[0]=4
			s.levels[1]=4
		9:s.chips+=3

static func tries(s:Dictionary)->int:
	return 1 if s.mode==3 else int(D.balance.tries)-int(s.kit==1)

static func evo(s:Dictionary,id:int)->int:
	if s.levels[id]>=5 and not s.path[id]:return 1
	if s.levels[id]>=10 and not s.mastery[id]:return 2
	return 0

static func choose(s:Dictionary,id:int,branch:int)->bool:
	if id not in range(9) or branch not in [1,2,3]:return false
	match evo(s,id):
		1:s.path[id]=branch
		2:s.mastery[id]=branch
		_:return false
	s.stats.paths.append([id,branch])
	return true

static func refunds_attempt(s:Dictionary,hand:int)->bool:
	return hand>=0 and s.mastery[hand]==3 and not s.rebate

static func banking(s:Dictionary,p:Dictionary)->int:
	var i:int=p.id
	s.round_hands[i]+=1
	if refunds_attempt(s,i):
		s.tries+=1
		s.rebate=true
	if s.path[i]==1 and i==8:s.cost[p.resolved[0]]+=15
	return int(s.path[i]==2)+2*int(s.path[i]==1 and i==1)

static func evolve_score(s:Dictionary,id:int,counts:Array,indices:Array)->Array:
	var base:=0.0
	var mult:=0.0
	var x:=1.0
	var y:=1.0
	if s.path[id]==1:
		match id:
			0:mult=6*(1+s.series)
			2:
				for i in indices:base+=s.values[i]+s.cost[s.values[i]]+s.dice[i].bonus[s.faces[i]]
			3:mult=8
			7:
				for v in range(1,7):
					if counts[v]==0 and v in s.values:mult+=v
	if s.path[id]==3:x=P.power(1.5,s.round_hands[id])
	if s.mastery[id]==1:y=D.balance.pair_mastery if id==2 else 2.0
	if s.mastery[id]==2:mult+=indices.size()*5
	match s.kit:
		2:
			if id==2:x*=1.6
			elif id not in [2,3]:x*=0.85
		4:
			if counts[1]==0:x*=0.7
		8:x*=2.0 if id<2 else 0.8
	return [base,mult,x,y]

static func unlock(s:Dictionary)->Array:
	var a:=[]
	var tests:=[s.phase in ["reward","shop","victory"],s.stats.hands[2]>=3,s.stats.hot>0,s.stats.hands[8]>0,
		s.stats.busts>=3,s.stats.max_risk>=3,s.owned.size()>=5,s.stats.hands[0]+s.stats.hands[1]>=2,
		s.stats.contracts>=2,s.phase=="victory",not s.synergies.is_empty(),s.stats.paths.size()>0,s.stats.best>=1000000,
		s.mode==1 and s.phase=="victory",s.stats.cleared.size()>=3,s.stats.etch.size()>=3]
	for i in tests.size():
		if tests[i] and not i in s.achieved:
			a.append(i)
			s.achieved.append(i)
	return a
