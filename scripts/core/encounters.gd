extends RefCounted
const D=preload("res://scripts/core/data.gd")
const M=preload("res://scripts/core/market.gd")
const Intents=preload("res://scripts/core/intents21.gd")
const STORIES=["spring14","press14","fire14","toll14"]
const DEALERS=["smith14","dealer14"]
const SECRETS=["crypt14","tower14"]
const ELITES=["warden14","moth14","lynx14"]
const RIVALS=["raven14","glass14","hound14","shade14"]

static func decorate(s:Dictionary,node:Dictionary,depth:int)->void:
	Intents.decorate(s,node,depth)
	var slot:=depth%5
	if node.type=="pack":
		if slot==2:node.room=STORIES[D.rand(s,"events",STORIES.size())]
		if slot==4:node.room=DEALERS[D.rand(s,"events",DEALERS.size())]
	if node.elite and depth>1:
		node.art=ELITES[D.rand(s,"events",ELITES.size())]
		if slot==4 and node.lane>0:node.secret="tower14"
	if node.type=="fight" and slot==3:node.secret="crypt14"

static func unlocked(s:Dictionary)->bool:
	match s.route.get("secret",""):
		"crypt14":return s.busts==0
		"tower14":return s.side.rerolls>=2
	return false

static func special(name:String)->bool:
	return name in STORIES or name in DEALERS or name in SECRETS

# Only the shopkeeper's physical offer is sampled, once, on entry.
static func enter(s:Dictionary,name:String)->void:
	s.phase="room"
	s.free=name
	var ev:={"done":false,"pick":-1,"rid":0,"upgrade":0,"prices":[0,0],"hand":s.stats.hands.find(s.stats.hands.max())}
	if name=="dealer14":
		var pool:=[]
		for rid in M.B.CURSES:
			if rid==110 and not s.dice.any(func(d):return d.etch.count(0)<6):continue
			if rid not in s.owned:pool.append(rid)
		if pool:ev.rid=pool[D.rand(s,"events",pool.size())]
		ev.prices=[4,3]
	if name=="smith14":
		for rid in s.active+s.reserve:
			if s.ranks.get(rid,1)<3:
				ev.upgrade=rid
				break
		ev.prices=[3,5]
	s.event=ev

static func allowed(s:Dictionary,index:int)->bool:
	if index not in [0,1] or s.phase!="room" or not special(s.free) or s.event.done:return false
	if s.chips<s.event.prices[index]:return false
	match s.free:
		"smith14":return bool(s.event.upgrade) if not index else s.slots<8
		"dealer14":
			if not index:return s.event.rid>0 and (s.active.size()<M.capacity(s) or s.reserve.size()<3)
			return s.uses.size()<2
		"spring14":return s.bolts>0 or index==1
		"toll14":return s.bolts<2 or index==1
	return true

static func act(s:Dictionary,index:int)->bool:
	if not allowed(s,index):return false
	var ev:Dictionary=s.event
	var price:int=ev.prices[index]
	var chips:=0
	match s.free:
		"spring14":
			if not index:s.bolts=0
			else:chips=4
		"press14":
			if not index:s.levels[ev.hand]+=1
			else:
				s.levels[0]+=1
				s.levels[1]+=1
		"fire14":
			if not index:s.plus[6]+=3
			else:s.cost[1]+=12
		"toll14":
			if not index:
				s.bolts+=1
				chips=9
			else:chips=3
		"smith14":
			if not index:
				if not M.give(s,ev.upgrade,price):return false
			else:s.slots+=1
		"dealer14":
			if not index:
				if not M.give(s,ev.rid,price):return false
			else:s.uses.append([2,price])
		"crypt14":
			if not index:s.flips+=1
			else:chips=5
		"tower14":
			if not index:
				for d in s.dice:d.points+=5
			else:s.levels[ev.hand]+=2
	s.chips+=chips-price
	s.stats.earned+=chips
	if price:s.stats.buys+=1
	ev.done=true
	ev.pick=index
	s.stats.events+=1
	return true

static func stake(s:Dictionary)->int:
	if s.phase!="reward" or s.fight.has("gamble"):return 0
	return mini(s.chips,int(s.paid_out/2.0))

static func gamble(s:Dictionary,pick:int)->bool:
	var wager:=stake(s)
	if not wager or pick not in [0,1]:return false
	var die:=1+D.rand(s,"gamble",6)
	var delta:=wager if int(die>3)==pick else -wager
	s.chips+=delta
	s.stats.earned+=maxi(0,delta)
	s.fight.gamble={"die":die,"delta":delta,"pick":pick}
	return true
