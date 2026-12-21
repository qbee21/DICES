class_name DiceRun
extends RefCounted
const D=preload("res://scripts/core/data.gd")
const S=preload("res://scripts/core/scoring.gd")
const P=preload("res://scripts/core/numbers.gd")
const M=preload("res://scripts/core/market.gd")
const R=preload("res://scripts/core/routes.gd")
const G=preload("res://scripts/core/progression.gd")
const K=preload("res://scripts/core/perks.gd")
const C=preload("res://scripts/core/contracts.gd")
const Builds=preload("res://scripts/core/builds.gd")
const T=preload("res://scripts/core/trophies.gd")
const Risk=preload("res://scripts/core/risk.gd")
const Heat=preload("res://scripts/core/heat26.gd")
const Combat=preload("res://scripts/core/combat.gd")
const Boss=Combat.Boss
const E=preload("res://scripts/core/encounters.gd")
const Actions19=preload("res://scripts/core/actions19.gd")
const Forge19=preload("res://scripts/core/forge19.gd")
const Rooms=preload("res://scripts/core/rooms.gd")
enum State {RoundStart,AwaitingRoll,Rolling,Evaluating,SelectingDice,AwaitingDecision,BankingScore,HotDiceAvailable,Bust,RoundWon,RoundLost,Transition}
var s: Dictionary
var preview: Dictionary={}
var last: Dictionary={}

func _init(key: String="",diff: int=0,save: Dictionary={},kit:int=0,mode:int=0) -> void:
	if save:
		s=save
		if not s.has("rerolls26"):
			s.rerolls26=s.series
			s.doubles=mini(Heat.MAX_DOUBLES,s.doubles)
		refresh_adaptation(s)
		recalc()
		return
	if key.is_empty(): key=Crypto.new().generate_random_bytes(5).hex_encode().to_upper()
	s={"version":int(D.balance.version),"key":key,"diff":diff,"streams":D.streams(key),"phase":"map","state":State.Transition,
	"stage":1,"map":[],"route":{},"rule":0,"muted":0,"shift":0,"limit":0,"target":0.0,"bank":0.0,"tries":0,"bolts":0,
	"counter":0,"infinity":0,"chips":int(D.balance.start),"slots":5,"active":[],"reserve":[],"owned":[],"paid":{},"uses":[],
	"levels":[1,1,1,1,1,1,1,1,1],"cost":[0,0,0,0,0,0,0],"plus":[0,0,0,0,0,0,0],"dice":[],"values":[],"faces":[],
	"goods":[],"refresh":0,"free":"","bonus":false,"paid_out":0,"debug":false,"endless":false,"elapsed":0.0,
	"stats":{"best":0.0,"mult":0.0,"rolls":0,"busts":0,"hot":0,"earned":0,"hands":[0,0,0,0,0,0,0,0,0],"buys":0,"mods":[],"cleared":[],"used":[]}}
	for i in 5: s.dice.append(D.die(i))
	K.init(s)
	G.setup(s,kit,mode)
	s.seals={}
	s.charge19=1
	s.stats.skills19=[0,0,0,0,0,0]
	s.stats.res19=[0,0,0,0,0,0]
	s.stats.tiers19=[0,0,0,0,0,0]
	s.stats.top19=[]
	s.stats.forged19=0
	s.stats.phases=0
	s.stats.counters={"ice17":0,"hex17":0,"poison21":0}
	s.stats.hex_hits=0
	s.stats.hidden={}
	s.trail=[]
	s.fight={}
	s.flips=1
	s.stats.trophies=[]
	s.stats.events=0
	s.stats.rivals={}
	s.stats.secrets=0
	s.stats.trophy_hits={}
	s.stats.path_shop=0
	s.stats.path_relic=0
	s.stats.bosses=0
	s.stats.elites=0
	s.stats.caches=0
	reset()
	R.extend(s)

func reset() -> void:
	s.values=[]
	s.faces=[]
	s.held=0
	s.mark=-1
	s.twins=false
	s.locked=0
	s.temp=0.0
	s.hot=0
	s.series=0
	s.rerolls26=0
	s.cooled26=0
	s.valve26=false
	s.extra26=false
	s.wager26=false
	s.streak=0
	s.risk=0
	s.doubles=0
	s.carry=0
	s.involved=0
	if s.get("side",{}):s.side.hot_one=false
	preview={}

func attempts_for(node:Dictionary)->Dictionary:
	var muted:=R.victim(s,node)
	var base:=G.tries(s)+int(19 in s.active and muted!=19)-int(node.challenge==10)
	var count:=maxi(1,base-int(s.debt))
	var pact:bool=98 in s.active and muted!=98 and count>1
	return {"tries":count-int(pact),"pact":pact}

func start(index: int,alternate:bool=false,hidden:String="") -> bool:
	if s.phase!="map" or index<0 or index>=s.map[s.stage-1].size(): return false
	if not R.accessible(s,index):return false
	if s.contract==3 and s.map[s.stage-1][index].challenge==2:return false
	var node:Dictionary=s.map[s.stage-1][index]
	if hidden:
		if alternate:return false
		node=Boss.hidden(s,node,s.stage,hidden)
		if not node:return false
		s.stats.hidden[s.stage]=hidden
	elif alternate:
		node=R.rival(node)
		if not node:return false
		s.stats.rivals[s.stage]=node.art
	# Only recheck an existing map estimate. Direct encounters without
	# a map estimate keep their base target.
	if s.get("adaptation",{}).get("stage",0)==s.stage:refresh_adaptation(s)
	return begin_fight19(node,index)

func begin_fight19(node:Dictionary,index:int=-1)->bool:
	s.state=State.RoundStart
	s.route=node
	if not node.get("wave19",false):s.trail.append(index)
	s.phase="round"
	C.init(s)
	s.rule=s.route.challenge
	s.shift=s.route.shift
	s.limit=s.route.limit
	s.muted=R.victim(s,s.route)
	s.target=R.target(s,s.route,s.stage)
	if node.get("wave19",false):s.target=Rooms.wave_target19(s)
	if s.route.type=="cache":
		s.tries=G.tries(s)+int(19 in D.relics(s))-int(s.rule==10)
		s.stats.caches+=1
		s.contract=-1
		s.rooms=[]
		s.fight={}
		s.bank=0.0
		s.refresh=0
		reset()
		M.generate(s,"treasury")
		return true
	var costs:=attempts_for(node)
	s.tries=costs.tries
	s.pact=costs.pact
	s.debt=0
	s.rebate=false
	s.rescued=false
	s.round_hands.fill(0)
	s.cheated=false
	s.sleights=0
	s.solo_paid=false
	s.released=false
	s.wind=false
	s.frozen={}
	K.discover(s)
	s.bank=0.0
	s.defer=0.0
	s.banks=0
	Combat.enter(s)
	if 91 in D.relics(s):s.bolts=mini(2,s.bolts+1)
	s.busts=0
	s.shield=false
	s.paid_dice=0
	s.refresh=0
	s.paid_out=0
	s.bonus=s.rule==3 or s.route.get("elite",false)
	for rid in D.relics(s):
		if rid not in s.stats.used: s.stats.used.append(rid)
	reset()
	last={}
	s.state=State.AwaitingRoll
	return true

func tactic(what:String,i:int)->bool:
	return Combat.command(s,what,i)

func forecast()->Dictionary:
	return Combat.preview(s,total(),preview)

func iced(i:int)->bool:
	return Combat.Intents.iced(s.fight,i)

func can_exchange()->bool:
	return choosing() and s.route.type=="boss" and s.bank<s.target and s.fight.trades<T.exchanges(s)

# Preview with private copies of only the mutable fields. Keep face upgrades and the boss aim.
func exchange_preview(i:int)->Dictionary:
	if not can_exchange() or iced(i) or i<0 or i>=s.values.size() or (s.held|s.locked)&(1<<i):return {}
	var given:int=s.values[i]
	if given==s.fight.cast[0]:return {}
	var shadow:=s.duplicate()
	shadow.values=s.values.duplicate()
	shadow.fight=s.fight.duplicate()
	shadow.fight.cast=s.fight.cast.duplicate()
	shadow.values[i]=s.fight.cast[0]
	shadow.fight.cast[0]=given
	if shadow.fight.flip==0:shadow.fight.flip=-1
	shadow.fight.exchanged=true
	shadow.fight.trades+=1
	var next:=S.evaluate(shadow)
	if next.id<0 or next.reach<s.risk:return {}
	var hit:=Combat.preview(shadow,P.add(s.defer,P.add(s.temp,next.score)),next)
	return {"values":shadow.values,"fight":shadow.fight,"hand":next,"hit":hit}

func exchange(i:int)->bool:
	var option:=exchange_preview(i)
	if option.is_empty():return false
	s.values=option.values
	s.fight=option.fight
	if s.fight.trades==2:T.record(s,72)
	preview=option.hand
	s.state=State.SelectingDice if s.held else (State.HotDiceAvailable if preview.hot else State.AwaitingDecision)
	return true

func power_preview(group:int,slot:int)->Dictionary:
	if not choosing():return {}
	return Actions19.change(s,group,slot)

func power(group:int,slot:int)->bool:
	var option:=power_preview(group,slot)
	if not option:return false
	s.charge19=0
	s.stats.skills19[group]+=1
	s.values=option.values
	preview=option.hand
	s.state=State.SelectingDice if s.held else (State.HotDiceAvailable if preview.hot else State.AwaitingDecision)
	return true

func recalc() -> void:
	preview=S.evaluate(s) if s.values.size()>0 else {}

func full_mask() -> int:
	return 15 if s.rule==2 else 31

func choosing() -> bool:
	return s.phase=="round" and s.state in [State.SelectingDice,State.AwaitingDecision,State.HotDiceAvailable]

func toggle(i: int) -> bool:
	if not choosing() or iced(i) or i<0 or i>=s.values.size() or s.locked & (1<<i): return false
	s.held^=1<<i
	s.state=State.SelectingDice if s.held else (State.HotDiceAvailable if preview.hot else State.AwaitingDecision)
	return true

func trick(kind:int,i:int)->bool:
	if not choosing() or iced(i) or i<0 or i>=s.values.size():return false
	var ids:=D.relics(s)
	match kind:
		-1,1:
			if Builds.charges(s,ids)<=0 or s.values[i]+kind not in range(1,7):return false
			var prev:int=s.values[i]
			s.values[i]+=kind
			if S.evaluate(s).id<0:
				s.values[i]=prev
				return false
			s.cheated=true
			s.sleights+=1
		2:
			if 56 not in ids:return false
			s.mark=-1 if s.mark==i else i
		3:
			if 57 not in ids or s.released or not s.locked&(1<<i):return false
			s.locked &= ~(1<<i)
			s.held &= ~(1<<i)
			s.released=true
		_:return false
	recalc()
	return true

func evolve(id:int,branch:int)->bool:
	if not G.choose(s,id,branch):return false
	refresh_adaptation(s,true)
	recalc()
	return true

func insured()->bool:
	return choosing() and preview.id==4 and s.path[4]==1 and not s.rescued

func next_risk() -> int:
	if not choosing() or (s.held & ~s.locked) or not s.locked: return 0
	return mini(4,s.risk+1+int(s.kit==9))

func hot_total()->float:
	var amount:=P.add(s.temp,preview.score)
	if 95 in D.relics(s) and s.hot<D.balance.chain_cap:amount=P.mul(amount,2.)
	return amount

func strike_fee()->int:
	return 2 if 112 in D.relics(s) and s.chips>=2 else 0

func can_roll(hot: bool=false) -> bool:
	if s.phase!="round": return false
	if choosing() and Heat.full(s):return false
	if hot: return choosing() and preview.hot
	return s.state==State.AwaitingRoll or (choosing() and s.held>0 and s.held!=full_mask())

func cool26()->bool:
	if not choosing() or not Heat.can_cool(s):return false
	s.cooled26=3
	s.fight.cooled26=true
	recalc()
	return true

func extend26()->bool:
	if not choosing() or not Heat.can_extend(s):return false
	s.extra26=true
	s.fight.extra26=true
	s.tries-=1
	recalc()
	return true

func can_all_in(hot:bool=false,odds:Dictionary={})->bool:
	if hot or not choosing() or not can_roll() or s.tries<2 or s.bank>=s.target:return false
	if s.fight.get("wager_used26",false) or insured() or S.Res19.protected_roll(s,preview):return false
	if s.shield or (not s.busts and 49 in D.relics(s)):return false
	if not odds:odds=Risk.odds(s,next_risk())
	return odds.misses>0 and odds.misses<odds.outcomes

func all_in(hot:bool=false,forced:Array=[])->bool:
	if not can_all_in(hot):return false
	s.fight.wager_used26=true
	s.wager26=true
	roll(false,forced)
	if choosing():
		var power:=total()
		bank()
		last.power26=power
	last.wager26=true
	return true

func can_double(odds:Dictionary)->bool:
	return s.rule!=4 and s.doubles<Heat.MAX_DOUBLES and odds.get("misses",0)>0 and not insured() and not S.Res19.protected_roll(s,preview)

# Overrides are physical face indices, used by deterministic tests and debug tools.
func roll(hot: bool=false,forced: Array=[],odds:Dictionary={}) -> bool:
	if not can_roll(hot): return false
	var again:=choosing()
	var double:=false
	if again and not hot and next_risk()==4:
		if not odds:odds=Risk.odds(s,4)
		double=can_double(odds)
	var energy:=S.Res19.prepare(s,preview)
	s.risk=0 if hot else next_risk()
	var insurance:bool=not hot and insured()
	var previous:Dictionary={}
	if insurance:
		previous.fight=s.fight.duplicate()
		previous.rerolls26=Heat.rolls(s)
		previous.valve26=s.get("valve26",false)
		for key in ["faces","values","held","locked","risk","series","streak","doubles","joker","pulse"]:
			previous[key]=s[key].duplicate() if s[key] is Array else s[key]
	s.state=State.Rolling
	last={}
	if hot:
		record_passives()
		s.temp=hot_total()
		if 1 in preview.resolved:s.side.hot_one=true
		s.involved|=preview.mask
		s.held=0
	s.locked=s.held
	var n:=4 if s.rule==2 else 5
	s.faces.resize(n)
	s.values.resize(n)
	for i in n:
		if s.locked & (1<<i): continue
		var f:=int(forced[i]) if i<forced.size() else D.rand(s,"dice",6)
		s.faces[i]=f
		s.values[i]=D.face(s,i,f)
	K.after_roll(s,again,hot)
	s.stats.rolls+=1
	s.side.rolls+=1
	if not again:s.side.attempts+=1
	if s.locked:s.side.held=true
	s.state=State.Evaluating
	if again:
		Heat.advance(s)
		s.series+=1
		if s.rule!=4:
			s.streak+=int(D.balance.risk[s.risk])+Heat.bonus(Heat.value(s))
			if double:s.doubles+=1
		if hot: s.hot+=1
	S.Res19.charge(s,energy)
	recalc()
	if preview.reach<s.risk:
		if S.Res19.rescue(s,energy):
			Heat.advance(s)
			last={"event":"rescue"}
			recalc()
			return true
		if insurance:
			s.merge(previous,true)
			Heat.advance(s)
			s.rescued=true
			s.state=State.AwaitingDecision
			last={"event":"rescue"}
			recalc()
			return true
		bust()
	else:
		if again and s.fight.effect=="ice17":Boss.clear_mark(s.fight)
		s.stats.max_risk=maxi(s.stats.max_risk,s.risk)
		if again:s.side.rerolls+=1
		if hot:
			s.side.hot+=1
			s.stats.hot+=1
		C.update(s)
		s.state=State.HotDiceAvailable if preview.hot else State.AwaitingDecision
	return true

func bust() -> void:
	s.state=State.Bust
	var response:Dictionary={}
	var ids:=D.relics(s)
	var old: float=s.bank
	var first: bool=s.busts==0
	s.busts+=1
	s.stats.busts+=1
	K.bust(s)
	Boss.clear_mark(s.fight)
	if first:
		if 81 in ids:earn(2)
	var keep:float=D.balance.pocket_pct*.01 if 94 in ids else 0.
	if first:
		keep+=.25*int(42 in ids)
		if 73 in s.stats.trophies and s.temp>0:
			keep+=.25
			T.record(s,73)
	if keep>0:s.defer=P.add(s.defer,floor(P.mul(s.temp,keep)))
	if not (first and 20 in ids):
		s.bolts+=1
		if s.bolts>=3:
			s.bolts=0
			s.bank=Combat.after_third(s,s.bank,ids)
	if not s.shield and not (first and 49 in ids):
		if s.bank<old:
			Combat.penalty(s)
			s.fight.block=0.0
			if s.route.type=="boss" and not s.fight.second and Boss.second(s,s.fight.hp[0]):
				s.fight.second=true
				s.stats.phases+=1
			s.fight.turn+=1
			s.fight.stun=false
			if s.route.type=="boss" and s.tries>1:Combat.prepare(s)
		else:
			response=Combat.preview(s,0.0,{})
			Combat.commit(s,response)
		s.tries-=1
	elif s.bank<old:Combat.penalty(s)
	if s.get("wager26",false):s.tries=0
	s.shield=false
	last={"event":"bust","attack":response,"risk":s.risk,"loss":old-s.bank,"values":s.values.duplicate(),"temp":s.temp}
	reset()
	finish_attempt()

func total() -> float:
	if preview.is_empty(): return 0
	return P.add(s.defer,P.add(s.temp,preview.score))

func earn(amount: int) -> void:
	s.chips+=amount
	s.stats.earned+=amount

func record_passives()->void:
	if not s.stats.trophies:return
	for entry in preview.log:
		if entry[0].begins_with("r") and int(entry[0].substr(1)) in s.stats.trophies:T.record(s,int(entry[0].substr(1)))

func bank() -> bool:
	if not choosing() or preview.id<0: return false
	s.state=State.BankingScore
	var hit:=forecast()
	var value:float=hit.damage
	var cost22:int=strike_fee()+hit.get("elements22",{}).get("fee",0)
	Combat.commit(s,hit)
	record_passives()
	if hit.cracked:T.record(s,74)
	if hit.bounty:earn(hit.bounty)
	last={"event":"bank","score":value,"attack":hit,"preview":preview,"values":s.values.duplicate()}
	Actions19.record(s,preview,value)
	s.stats.best=maxf(s.stats.best,value)
	s.stats.mult=maxf(s.stats.mult,preview.mult)
	s.stats.hands[preview.id]+=1
	s.bank=hit.bank
	for i in s.values.size():
		if preview.mask&(1<<i) and preview.resolved[i]==1:s.side.one=true
	if s.side.hot_one:s.side.one=true
	if preview.id==6:s.side.houses+=1
	s.chips-=cost22
	var benefits:=K.on_bank(s,preview)
	earn(benefits.chips+G.banking(s,preview))
	earn(S.Res19.craft(s,preview))
	s.bolts=hit.marks
	s.defer=0.0
	s.involved|=preview.mask
	for i in s.dice.size():
		if s.rule==7 or not (s.involved & (1<<i)): continue
		var d: Dictionary=s.dice[i]
		if d.trait_id in [9,16] and not (s.paid_dice & (1<<i)):
			earn(1 if d.trait_id==9 else 2)
			s.paid_dice|=1<<i
		if d.trait_id==25: d.growth+=10
	var carry:=int(s.streak/2.0) if not s.banks and 41 in D.relics(s) else 0
	s.banks+=1
	s.tries-=1
	reset()
	s.carry=carry
	finish_attempt()
	return true

func push(keep_playing:bool)->bool:
	if s.phase!="push":return false
	s.phase="round"
	if keep_playing:
		s.state=State.AwaitingRoll
		s.stake=true
	else:
		s.side.secured=true
		finish_attempt()
	return true

func finish_attempt() -> void:
	C.update(s)
	if s.route.get("wave19",false) and (s.bank>=s.target or s.tries<=0):
		Rooms.finish_wave19(s)
		s.state=State.Transition
		return
	if s.bank>=s.target:
		if C.can_push(s):
			s.phase="push"
			s.state=State.Transition
			return
		s.state=State.RoundWon
		var ids:=D.relics(s)
		if s.route.type=="boss":s.charge19=1
		if s.route.type=="boss":s.flips+=1+int(s.route.get("hidden",false))
		if E.unlocked(s):Boss.unlock(s)
		s.paid_out=maxi(0,R.payout(s,s.route)-int(s.fight.tax))+int(s.fight.prize)+s.tries*(2 if 24 in ids else 1)
		if s.banks>=2 and not s.busts:s.paid_out+=int(D.balance.clean_bonus)
		if 83 in ids and s.chips<=4:s.paid_out+=3
		earn(s.paid_out)
		C.finished(s)
		if 35 in ids: s.counter+=1
		if 50 in ids: s.infinity+=1
		if s.rule: s.stats.cleared.append(s.rule)
		s.rule=0
		s.muted=0
		s.phase="victory" if s.stage==s.goal else "reward"
	elif s.tries<=0:
		s.state=State.RoundLost
		s.phase="lost"
		s.muted=0
		s.rule=0
	else: s.state=State.AwaitingRoll

func gamble(pick:int)->bool:
	if T.choices(s):return false
	return E.gamble(s,pick)

func take_trophy(slot:int)->bool:
	return T.claim(s,slot)

# Measure one opening attempt in a neutral fight. All mutable state, including
# growing engravings, temporary points and item draws, belongs to the probe.
func estimate_power()->float:
	return _sample_power(s)

static func _sample_power(state:Dictionary)->float:
	var snapshot:=state.duplicate()
	snapshot.phase="round"
	snapshot.map=[]
	snapshot.values=[]
	snapshot.streams=D.streams("DICES-power-v1")
	snapshot.contract=-1
	var probe:=DiceRun.new("",0,snapshot.duplicate(true))
	probe.begin_fight19({"type":"fight","art":"fight","kind":0,"elite":false,"challenge":0,"shift":0,"limit":0})
	var ready:=probe.s
	var items:=RandomNumberGenerator.new()
	items.seed=21074
	var throws:=R.Scaling.throws()
	var scores:Array[float]=[]
	for i in R.Scaling.sample_count(ready.dice):
		probe.s=ready.duplicate(true)
		probe.preview={}
		items.randi()
		probe.s.streams.items=items.state
		probe.roll(false,throws[i])
		if probe.choosing():
			var hot:bool=probe.preview.hot
			if not hot:probe.s.held=probe.preview.mask
			probe.roll(hot,throws[i+R.Scaling.SAMPLES])
		var sample:=probe.total()
		if sample and probe.s.get("elements22",[]):
			var effects:=Combat.Elements.plan(probe.s,D.relics(probe.s))
			sample=Combat.Elements.boost(sample,effects.bonus)
		scores.append(sample)
	return R.Scaling.power(scores)

# Only the map can change this snapshot. Older saves have no loadout key.
static func refresh_adaptation(state:Dictionary,force:bool=false)->void:
	if state.phase!="map" or state.stage<2:return
	var current:Dictionary=state.get("adaptation",{})
	var active:Array=state.active.duplicate()
	active.sort()
	if not force and current.get("stage",0)==state.stage and current.get("active")==active and current.get("chips")==state.chips:return
	var power:=_sample_power(state)
	var factor:=R.Scaling.factor(power,R.Scaling.reference_power(state.stage))
	state.adaptation={"stage":state.stage,"power":power,"factor":factor,"active":active,"chips":state.chips}

func advance() -> bool:
	if T.choices(s):return false
	match s.phase:
		"victory":
			s.endless=true
			s.phase="reward"
		"reward","shop","room":
			s.state=State.Transition
			if s.phase=="shop" and not s.free:M.close_shop(s)
			if s.phase=="reward":
				s.rooms=[]
				if s.side.prize:s.rooms.append(s.side.prize)
				if s.bonus:s.rooms.append("rare")
				if E.unlocked(s):
					s.rooms.append(s.route.secret)
					s.stats.secrets+=1
				s.rooms.append(s.route.room)
			if s.rooms:
				Rooms.enter(s,s.rooms.pop_front())
			else:
				s.lane=s.route.lane
				s.fight={}
				s.contract=-1
				s.side={}
				s.stage+=1
				s.phase="map"
				s.goods=[]
				R.extend(s)
				R.validate_stage(s)
				refresh_adaptation(s)
		_:return false
	return true

func use_item(index: int,di: int=0,f: int=0,v: int=1,hand: int=2,sell: bool=false) -> bool:
	if index<0 or index>=s.uses.size(): return false
	var item: Array=s.uses[index]
	if sell:
		if s.phase!="shop": return false
		s.chips+=int(item[1]/2.0)
	else:
		match item[0]:
			1:
				if not M.refresh(s,true): return false
			2:
				if s.phase!="round": return false
				s.tries+=1
			3: s.bolts=0
			4,5,6:
				if not M.upgrade(s,["face","level","value"][item[0]-4],0,di,f,v,hand,0): return false
			7:
				if s.phase!="round" or not s.rule or (s.rule==2 and choosing()): return false
				if s.rule==10 or s.muted==19: s.tries+=1
				s.rule=0
				s.muted=0
			8:
				if s.phase!="round" or s.shield: return false
				s.shield=true
	s.uses.remove_at(index)
	if s.phase=="map":R.validate_stage(s)
	refresh_adaptation(s,true)
	recalc()
	return true
