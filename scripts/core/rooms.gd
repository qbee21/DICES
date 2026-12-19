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
	if name not in NAMES:
		M.generate(s,"" if name=="shop" else name)
		return
	s.phase="room"
	s.free=name
	s.event={"done":false,"roll":0,"gain":0,"pick":0,"bonus":FUSIBLE[D.rand(s,"reward",FUSIBLE.size())],"offer":M.pick(s,"r",s.owned,true,"reward",2)}
	if name=="arcade":s.event.roll=1+D.rand(s,"reward",6)

static func act(s:Dictionary,a:int,b:int,die:int,pick:int)->bool:
	if E.special(s.free):return E.act(s,pick)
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
