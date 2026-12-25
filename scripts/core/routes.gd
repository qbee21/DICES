class_name Routes
extends RefCounted
const D=preload("res://scripts/core/data.gd")
const P=preload("res://scripts/core/numbers.gd")

const Scaling=preload("res://scripts/core/scaling.gd")
const E=preload("res://scripts/core/encounters.gd")
const Elites21=preload("res://scripts/core/elites21.gd")
const Rooms=preload("res://scripts/core/rooms.gd")

const TOUGH_FIGHT_MULTIPLIER:=1.12
const ASCENT_ELITE_BONUS:=3

# Each chapter fans out by half a row, then converges to a single gate.
# Both the UI and the validator use the same edges.
static func width(depth:int,goal:int)->int:
	if depth%5==0 or depth==goal:return 1
	return 4 if depth%5 in [2,4] else 3

static func links(n:int,m:int,i:int)->Array:
	if m==1:return [0]
	if n==1:return range(m)
	if n==m:return [i]
	if m>n:return [i,i+1]
	if i==0:return [0]
	if i==n-1:return [m-1]
	return [i-1,i]

static func accessible(s:Dictionary,index:int)->bool:
	if index<0 or index>=s.map[s.stage-1].size():return false
	if s.stage==1 or s.lane<0:return true
	var prev:Array=s.map[s.stage-2]
	return s.lane<prev.size() and index in prev[s.lane].exits

static func extend(s: Dictionary) -> void:
	while s.map.size()<maxi(20,s.stage+5):
		var nodes: Array=[]
		var depth:int=s.map.size()+1
		var n:=width(depth,s.goal)
		s.missions.append(D.rand(s,"map",7))
		var layout:Array
		var flip:=D.rand(s,"map",2)==1
		if n==1:layout=["boss"]
		elif n==4:
			layout=["elite","fight","pack","elite"] if flip else ["elite","pack","fight","elite"]
		elif depth%5==3:layout=["fight","cache","pack"] if flip else ["pack","cache","fight"]
		else:layout=["fight","elite","cache"] if depth==1 or not flip else ["cache","elite","fight"]
		for i in n:
			var encounter:String=layout[i]
			# Keep the normal fight and cache available on the parallel branches.
			var ascent_elite:=D.ascent(s.diff)>=3 and depth%5==3 and encounter=="pack"
			if ascent_elite:encounter="elite"
			var elite:=encounter=="elite"
			var c:=1+D.rand(s,"challenge",10) if elite else 0
			var room: String=["shop","workshop","training","treasury"][D.rand(s,"map",4)]
			if D.rand(s,"map",100)<40:room=Rooms.NAMES[D.rand(s,"map",Rooms.NAMES.size())]
			if encounter=="fight":room="shop"
			if encounter=="cache":room="treasury"
			if encounter=="boss":room="vault"
			if elite and i==0:room="shop"
			var art:String=encounter
			if encounter=="pack":
				art=["pack","medics","sappers"][(depth%5-2+int((depth-1)/5.0))%3]
			if encounter=="boss":art="boss"+str(1+int((depth-1)/5.0)%4)
			var node:={"type":encounter,"art":art,"kind":2 if elite else 0,"elite":elite,"lane":i,"room":room,"challenge":c,"limit":D.rand(s,"challenge",9),"shift":1+D.rand(s,"challenge",5),"victim":D.rand(s,"challenge",840),"exits":links(n,width(depth+1,s.goal),i)}
			if ascent_elite:node.ascent_elite=true
			E.decorate(s,node,depth)
			Elites21.decorate(s,node,depth)
			Rooms.decorate19(node,depth,s.goal)
			nodes.append(node)
		s.map.append(nodes)

# A die showing only non-scoring values cannot rescue a roll unless
# another die can match it. Do not offer a completely dead challenge.
static func has_scoring_roll(s: Dictionary,rule: int) -> bool:
	var seen:={}
	for i in (4 if rule==2 else 5):
		var faces:Array=s.dice[i].faces
		for v in faces:
			if v==5 or (v==1 and rule!=1) or seen.has(v):return true
		for v in faces:seen[v]=true
	return false

static func validate_stage(s: Dictionary) -> void:
	for node in s.map[s.stage-1]:
		if node.challenge in [1,2] and not has_scoring_roll(s,node.challenge):
			node.challenge=5

static func rival(node:Dictionary)->Dictionary:
	if node.type!="boss" or node.get("rival",false):return {}
	var other:=node.duplicate()
	other.art=E.RIVALS[int(node.art.right(1))-1]
	other.rival=true
	return other

static func growth(node:Dictionary,stage:int)->float:
	var rates:Array=D.balance.growth.power
	if node.get("art","") in ["mage21","chemist21","medics","necro21","warden14","moth14"]:
		rates=D.balance.growth.control
	elif node.get("type","") in ["boss","pack","elite"]:
		rates=D.balance.growth.tactical
	# Each opponent uses its own curve throughout, independent of previous route choices.
	var result:=P.power(rates[0],clampi(stage-5,0,15))
	var remaining:=stage-20
	for tier in range(1,rates.size()):
		if remaining<=0:break
		var count:=remaining if tier==rates.size()-1 else mini(5,remaining)
		result=P.mul(result,P.power(rates[tier],count))
		remaining-=count
	return result

static func target(s: Dictionary,node: Dictionary,stage: int) -> float:
	if node.get("type")=="cache":return 0.0
	var b:=D.balance
	var base: float=b.targets[mini(19,stage-1)]
	if s.mode==2:base=b.targets[mini(19,int((stage-1)*1.6))]
	if s.mode==3:base*=0.58
	if D.ascent(s.diff)>0 or s.diff==D.TEST_DIFFICULTY:
		base=P.mul(base,growth(node,stage))
	elif stage>20:base=P.mul(base,P.power(b.endless,stage-20))
	var level:=D.difficulty_index(s.diff)
	var factor: float=[1.0,b.hard,b.challenge+level*0.06][node.kind]
	if node.challenge==2: factor=b.four
	if node.challenge==10: factor=b.short
	if node.get("hidden",false):factor*=float(b.hidden_hp)
	if node.get("rival",false):factor*=float(b.rival_hp)
	if node.get("elite",false):factor*=float(b.elite)
	if D.ascent(s.diff)>=2 and node.type=="fight":factor*=TOUGH_FIGHT_MULTIPLIER
	return floor(P.mul(base,factor*b.difficulty[level]*Scaling.at(s,stage))+0.00001)

static func victim(s: Dictionary,node: Dictionary) -> int:
	if node.challenge!=6 or s.active.is_empty(): return 0
	var sorted: Array=s.active.duplicate()
	sorted.sort()
	return sorted[node.victim%sorted.size()]

static func payout(s: Dictionary,node: Dictionary) -> int:
	if node.get("type")=="cache":return 0
	var pay:=int(D.balance.reward[node.kind])
	if node.get("type")=="pack":pay+=3
	if node.get("type")=="boss":pay+=6
	if node.get("hidden",false):pay+=int(D.balance.hidden_pay)
	if node.get("rival",false):pay+=int(D.balance.rival_pay)
	if node.challenge==3 and (s.phase=="map" or s.rule==3): pay=3
	if node.get("elite",false):pay+=3
	if node.get("ascent_elite",false):pay+=ASCENT_ELITE_BONUS
	if node.get("elite",false) and node.get("affix21","")=="greed21":pay+=Elites21.GREED_REWARD
	if s.kit==9 or s.mode==3:pay*=2
	var result:=pay*(2 if 43 in D.relics(s) else 1)+(2 if 16 in D.relics(s) else 0)+(5 if node.kind==2 and 34 in D.relics(s) else 0)
	return maxi(0,result-3*int(93 in D.relics(s)))
