extends RefCounted
const D=preload("res://scripts/core/data.gd")
const E=preload("res://scripts/core/encounters.gd")
const M=preload("res://scripts/core/market.gd")
const NAMES=["forge","pawn","lab","altar","casino","scrap","black","vault","arcade"]
const FUSIBLE=[1,2,3,4,5,6,7,8,10,11,12,13,14,15,17,18,20,21,22,23,24]

static func enter(s:Dictionary,name:String)->void:
	if E.special(name):
		E.enter(s,name)
		return
	if name in ["lab","black","vault"]:
		M.generate(s,name)
		return
	if name in PLACES19 and name!="grandforge":
		enter19(s,name)
		return
	if name not in NAMES and name!="grandforge":
		M.generate(s,"" if name=="shop" else name)
		return
	s.phase="room"
	s.free=name
	s.event={"done":false,"roll":0,"gain":0,"pick":0,"bonus":FUSIBLE[D.rand(s,"reward",FUSIBLE.size())],"offer":M.pick(s,"r",s.owned,true,"reward",2)}
	if name=="arcade":s.event.roll=1+D.rand(s,"reward",6)

static func act(s:Dictionary,a:int,b:int,die:int,pick:int)->bool:
	if E.special(s.free):return E.act(s,pick)
	if s.free in PLACES19 and s.free!="grandforge":return act19(s,pick,die,a)
	if s.phase!="room" or s.event.done or die<0 or die>=5:return false
	var d:Dictionary=s.dice[die]
	var list:Array=s.active+s.reserve
	var cash:int=0
	match s.free:
		"forge":
			if d.fused or not d.trait_id or d.trait_id==s.event.bonus:return false
			d.fused=s.event.bonus
			s.stats.mods.append(d.fused)
		"pawn","altar","scrap":
			if a not in list:return false
			var copy:=s.duplicate(true)
			copy.phase="shop"
			if s.free=="scrap":
				if b==a or b not in list or not s.event.offer:return false
				if not M.move(copy,b,true):return false
			if not M.move(copy,a,true):return false
			if s.free=="scrap" and not M.give(copy,s.event.offer):return false
			if s.free=="altar" and (b==a or b not in copy.active):return false
			s.active=copy.active
			s.reserve=copy.reserve
			s.paid=copy.paid
			s.owned=copy.owned
			s.stats.salvage+=1
			if s.free=="pawn":cash=maxi(4,int(s.paid.get(a,0)*1.5))
			if s.free=="altar":
				s.blessed=b
		"casino":
			if s.chips<3 or pick not in [0,1]:return false
			s.chips-=3
			s.event.roll=1+D.rand(s,"reward",6)
			if s.event.roll%2==pick:cash=8
		"arcade":
			if pick not in [0,1]:return false
			var old:int=s.event.roll
			s.event.previous=old
			s.event.roll=1+D.rand(s,"reward",6)
			if s.event.roll==old:cash=3
			elif (s.event.roll>old)==bool(pick):cash=7
		_:return false
	s.chips+=cash
	s.stats.earned+=cash
	s.event.done=true
	s.event.gain=cash
	s.event.pick=pick
	return true

# A detour replaces the regular stop after a battle. It never changes map edges.
const PLACES19=["alchemist19","grandforge","casino19","seer19","cursed19","arena19"]
const FEES19=[0,3,5]
const PRIZES19=[4,9,14]
const ENEMIES19=["pack","medics","sappers"]
const P19=preload("res://scripts/core/numbers.gd")

static func decorate19(node:Dictionary,depth:int,goal:int)->void:
	var slot:=depth%5
	if node.type=="fight":
		node.detour19=["","alchemist19","seer19","casino19","arena19"][slot]
		if slot==2 and depth+1==goal:node.detour19="casino19"
	elif node.elite and node.lane>0:
		node.detour19="grandforge" if slot in [1,4] else "cursed19"
	elif node.type=="pack" and slot==3:
		node.detour19="arena19"

static func detour19(s:Dictionary)->bool:
	if s.phase!="round" or s.get("banks",0) or s.get("values",[]) or s.get("side",{}).get("rolls",0):return false
	if not s.route.has("detour19") or s.route.get("wave19",false) or s.route.room==s.route.detour19:return false
	var chosen:Dictionary=s.route.duplicate()
	chosen.shop19=chosen.room=="shop"
	chosen.room=chosen.detour19
	s.route=chosen
	return true

static func enter19(s:Dictionary,name:String)->void:
	s.phase="room"
	s.free=name
	var ev:={"done":false,"pick":-1,"roll":0,"gain":0,"offer":0,"loss":0}
	match name:
		"alchemist19":
			ev.options=[]
			for pool in [[3,6,8,9],[7,12,13,15],[10,11,18,19]]:
				ev.options.append(pool[D.rand(s,"events",pool.size())])
		"seer19":
			ev.lane=-1
			if s.stage<s.map.size():
				for lane in s.route.get("exits",[]):
					var dest:Dictionary=s.map[s.stage][lane]
					if dest.type in ["pack","fight"]:
						ev.lane=lane
						ev.old_room=dest.room
						ev.enemy=dest.art
						break
		"cursed19":
			ev.offer=M.pick(s,"r",s.owned+M.B.CURSES,true,"events",4)
		"arena19":
			ev.wave=0
			ev.origin=s.route.duplicate(true)
			ev.base=s.target
			ev.total=0
	s.event=ev

static func allowed19(s:Dictionary,pick:int,die:int=0,rid:int=0)->bool:
	if s.phase!="room" or s.free not in PLACES19 or s.event.done or die not in range(5):return false
	var ev:Dictionary=s.event
	match s.free:
		"alchemist19":
			return pick in range(3) and s.chips>=2 and ev.options[pick] not in [s.dice[die].trait_id,s.dice[die].fused]
		"casino19":
			if pick not in [0,1]:return false
			if not rid:return s.chips>=4
			if rid not in s.active+s.reserve:return false
			var copy:=s.duplicate(true)
			copy.phase="shop"
			return M.move(copy,rid,true)
		"seer19":
			return ev.lane>=0 and pick in [0,1] and s.chips>=2
		"cursed19":
			if not ev.offer or ev.offer in s.owned or pick!=0 or s.debt:return false
			if s.mode==3 and s.bolts>=2:return false
			return s.active.size()<M.capacity(s) or s.reserve.size()<3
		"arena19":
			return pick==0 and ev.wave in range(3) and s.chips>=FEES19[ev.wave]
	return false

static func stake19(s:Dictionary,rid:int)->int:
	if not rid:return 8
	return 6+2*int(D.items["r"+str(rid)].tier)+2*(s.ranks.get(rid,1)-1)

static func act19(s:Dictionary,pick:int,die:int,rid:int)->bool:
	if not allowed19(s,pick,die,rid):return false
	var ev:Dictionary=s.event
	match s.free:
		"alchemist19":
			s.chips-=2
			s.dice[die].trait_id=ev.options[pick]
			s.dice[die].growth=0
			s.stats.mods.append(ev.options[pick])
			ev.die=die
		"casino19":
			if not rid:s.chips-=4
			ev.roll=1+D.rand(s,"gamble",6)
			ev.win=int(ev.roll>3)==pick
			if ev.win:
				ev.gain=stake19(s,rid)
				s.chips+=ev.gain
				s.stats.earned+=ev.gain
			elif rid:
				# Use the same slot-capacity checks as a sale, but pay no refund.
				var wallet:int=s.chips
				s.phase="shop"
				M.move(s,rid,true)
				s.phase="room"
				s.chips=wallet
				ev.loss=rid
		"seer19":
			var dest:Dictionary=s.map[s.stage][ev.lane]
			dest.room=["grandforge","treasury"][pick]
			dest.erase("detour19")
			s.chips-=2
		"cursed19":
			if not M.give(s,ev.offer):return false
			if s.mode==3:s.bolts=2
			else:s.debt=1
		_:return false
	ev.pick=pick
	ev.done=true
	s.stats.events+=1
	return true

static func wave_target19(s:Dictionary,wave:int=-1)->float:
	var index:int=wave if wave>=0 else s.event.wave
	return floorf(P19.mul(s.event.base,[.75,1.10,1.65][index]))

static func wave19(run)->bool:
	var s:Dictionary=run.s
	if s.free!="arena19" or not allowed19(s,0):return false
	var ev:Dictionary=s.event
	var node:Dictionary=ev.origin.duplicate(true)
	node.erase("secret")
	node.erase("detour19")
	node.merge({"wave19":true,"type":"pack","art":ENEMIES19[ev.wave],"elite":false,"challenge":0,"kind":0},true)
	s.contract=-1
	s.chips-=FEES19[ev.wave]
	return run.begin_fight19(node)

static func finish_wave19(s:Dictionary)->void:
	var ev:Dictionary=s.event
	var win:bool=s.bank>=s.target
	ev.gain=PRIZES19[ev.wave] if win else 0
	ev.total+=ev.gain
	s.chips+=ev.gain
	s.stats.earned+=ev.gain
	if not ev.wave:s.stats.events+=1
	ev.wave+=1
	ev.done=not win or ev.wave==3
	ev.win=win
	s.phase="room"
	s.route=ev.origin
	s.muted=0
	s.rule=0
	s.fight={}

const SHOP_FEE19:=3

static func can_visit19(s:Dictionary)->bool:
	return s.phase=="room" and s.free in PLACES19 and s.free==s.route.get("room","") and s.route.get("shop19",false) and not s.rooms

static func visit19(s:Dictionary)->bool:
	if not can_visit19(s) or s.chips<SHOP_FEE19:return false
	s.chips-=SHOP_FEE19
	s.route.shop19=false
	s.refresh=0
	s.stats.visits19=s.stats.get("visits19",0)+1
	M.generate(s)
	return true

static func auto19(s:Dictionary)->bool:
	if s.phase!="room":return false
	match s.free:
		"alchemist19":
			for i in 5:
				if not s.dice[i].trait_id and act19(s,0,i,0):return true
		"seer19":return act19(s,1,0,0)
		"cursed19":return act19(s,0,0,0)
		"casino19":return act19(s,0,0,0)
	return false
