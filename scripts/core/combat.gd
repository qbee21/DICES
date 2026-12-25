extends RefCounted
const D=preload("res://scripts/core/data.gd")
const P=preload("res://scripts/core/numbers.gd")
const G=preload("res://scripts/core/progression.gd")

const Elements=preload("res://scripts/core/elements22.gd")
const Elites=preload("res://scripts/core/elites21.gd")
const Intents=preload("res://scripts/core/intents21.gd")
const Boss=preload("res://scripts/core/bosses.gd")
const Res19=preload("res://scripts/core/resonance19.gd")
const Heat=preload("res://scripts/core/heat26.gd")

# Damage is held in the existing bank. Only groups need a distribution.
static func enter(s:Dictionary)->void:
	var pack:bool=s.route.type=="pack"
	var cap:float=floor(P.mul(s.target,0.3))
	s.fight={"effect":"","marked":-1,"turn":0,"pick":0,"block":0.0,"tax":0,
		"hp":[cap,minus(s.target,cap)] if pack else [s.target],"stun":false,"spent":false}
	s.fight.maxhp=s.fight.hp.duplicate()
	Elites.enter(s)
	if s.route.type=="boss":s.stats.bosses+=1
	if s.route.elite:s.stats.elites+=1

static func minus(a:float,b:float)->float:
	if b>=a:return 0.0
	if b<=0:return a
	if a<P.LIMIT:return a-b
	return P.mul(a,1.0-pow(10.0,P.exponent(b)-P.exponent(a)))

static func command(s:Dictionary,what:String,i:int)->bool:
	if s.phase!="round" or s.bank>=s.target:return false
	var f:Dictionary=s.fight
	if s.route.type=="boss":return false
	if what=="target":
		if i<0 or i>=f.hp.size() or f.hp[i]<=0:return false
		f.pick=i
		return true
	if what=="jam":
		if s.tries<=1 or f.spent or s.side.rerolls<2 or 64 not in D.relics(s):return false
		f.stun=not f.stun
		return true
	return false

static func after_third(s:Dictionary,bank:float,ids:Array)->float:
	var keep:=0.5 if s.rule==5 else (0.85 if 39 in ids else 0.7)
	return floor(P.mul(bank,keep)+0.0000001)

static func preview(s:Dictionary,total:float,p:Dictionary)->Dictionary:
	var f:Dictionary=s.fight
	var ids:=D.relics(s)
	if s.get("wager26",false):total=P.mul(total,2.)
	var value:float=floor(P.mul(total,Intents.POISON_MULT)) if Intents.poisoned(f,p) else total
	var hand:int=p.get("id",-1)
	var elemental:Dictionary=Elements.plan(s,ids) if hand>=0 and (s.get("elements22",[]) or s.series>=Elements.MAX_SERIES) else {}
	if elemental:value=Elements.boost(value,elemental.bonus)
	var metal:=Res19.tier(p,Res19.Group.METAL)
	var bypass:bool=metal==5 or (65 in ids and hand>=7) or (108 in ids and s.series>0 and hand in [2,3])
	var guard26:=Heat.guard_percent(Heat.value(s))
	if guard26:value=floor(P.mul(value,(100-guard26)*.01)+.000001)
	var current_block:=Boss.active_block(f,hand)
	var cracked:bool=not bypass and current_block>0 and value>0 and 74 in s.stats.trophies
	var barrier:float=floor(P.mul(current_block,.5)) if cracked else current_block
	if metal>=3 and not bypass:barrier=floor(P.mul(barrier,.7)+.0000001)
	var damage:float=minus(value,0.0 if bypass else barrier)
	var order:int=f.pick
	var hp:Array=f.hp.duplicate()
	if hp.size()==2 and order==1 and f.turn==0 and hp[0]>0:
		# The opening weak point applies only to damage spent on the guard.
		damage=P.add(damage,minf(damage,floor(P.mul(hp[1],0.5))))
	var arc:=0.
	if elemental and elemental.split and damage>0:
		arc=minf(hp[1-order],floorf(P.mul(damage,elemental.split*.01)))
		damage=P.add(damage,arc)
	# Resolve cursed faces in the same forecast that drives the HP bars.
	var bank:=P.add(s.bank,damage)
	var applied:=damage
	var marks:int=s.bolts+int(elemental.get("dark",false))
	if p.has("mask"):
		for i in s.values.size():
			if p.mask & (1<<i) and s.dice[i].etch[s.faces[i]]==11:marks+=1
	var cursed:bool=f.effect=="hex17" and bool(p.get("mask",0)&(1<<maxi(0,f.marked)))
	if cursed:marks+=1
	var before_penalty:=bank
	while marks>=3:
		marks-=3
		bank=after_third(s,bank,ids)
	if bank<before_penalty:
		if bank<s.bank:
			var shadow:=s.duplicate()
			shadow.fight=f.duplicate()
			shadow.fight.hp=hp
			shadow.bank=bank
			penalty(shadow)
			bank=shadow.bank
		applied=minus(bank,s.bank)
	var left:=applied
	if arc>0:
		arc=minf(arc,minf(left,hp[1-order]))
		hp[1-order]=minus(hp[1-order],arc)
		left=minus(left,arc)
	for k in hp.size():
		var j:int=(order+k)%hp.size()
		var before:float=hp[j]
		hp[j]=minus(before,left)
		left=minus(left,before)
	if bank>=s.target:hp.fill(0.0)
	var no_reply:bool=s.bank>=s.target or s.tries<=1 or f.stun or (63 in ids and hand==5)
	var answer:=0.0
	var tax:=0
	var loss:=minus(before_penalty,bank)
	var heal:=0.0
	var effect:=""
	var repeat_hand:=-1
	if s.route.type=="boss":
		# A bust uses a turn but is not a strike. Mastery can refund the last try.
		if not s.banks and hand>=0 and hp[0]>0 and (s.tries>1 or G.refunds_attempt(s,hand)):
			var power:=Boss.power(s.diff,s.route.art)
			if power=="repeatShield":
				answer=floor(P.mul(s.target,.12))
				repeat_hand=hand
			else:
				effect=power
	elif not no_reply and hp.max()>0:
		match s.route.type:
			"pack":
				if hp[1]>0:answer=floor(P.mul(s.target,D.balance.guard_rate))
				if hp[0]>0:
					match s.route.art:
						"medics":
							# A missed roll has no strike. Only a wounded, living guard can heal.
							if hp[1]>0 and p.has("mask") and damage>0:
								heal=minf(minus(f.maxhp[1],hp[1]),floor(P.mul(s.target,D.balance.heal_rate)))
								hp[1]=P.add(hp[1],heal)
								bank=minus(bank,heal)
						"sappers":
							if f.turn%2==1:answer=P.add(answer,floor(P.mul(s.target,D.balance.bomb_rate)))
						"pack":tax=Intents.theft(s)
			"fight":
				if s.route.art=="fight" and f.turn==0 and hand<2:tax=1
			"elite":
				match s.route.art:
					"warden14":
						if hand<4:
							answer=floor(P.mul(s.target,.09))
							if hand>=0:effect="ice17"
					"moth14":
						if not Boss.has_face(p,5):
							tax=2
							if hand>=0:effect="hex17"
					"lynx14":
						if s.series<1:answer=floor(P.mul(s.target,.12))
					_:
						if hand<3:answer=floor(P.mul(s.target,.06))
	var marked:=Boss.slot(s) if effect else -1
	var hit:={"effect":effect,"marked":marked,"cursed":cursed,"hand":hand,"cracked":cracked,
		"barrier":barrier,"damage":damage,"bank":bank,"marks":marks,"loss":loss,"heal":heal,
		"hp":hp,"block":answer,"tax":tax,"pierce":bypass}
	if repeat_hand>=0:hit.repeat_hand=repeat_hand
	Elites.apply(s,p,hit,no_reply)
	Intents.apply(s,p,hit,no_reply)
	# The strike can overkill. Enemy healing and revival happen after impact.
	hit.net=applied
	hit.removed=0.
	for j in f.hp.size():
		hit.removed=P.add(hit.removed,minus(f.hp[j],hit.hp[j]))
	hit.wager26=s.get("wager26",false)
	if elemental:
		hit.elements22=elemental
		elemental.arc=arc
		if hit.block and "frost22" in s.get("elements22",[]):hit.block=floorf(P.mul(hit.block,.75))
	return hit

static func commit(s:Dictionary,hit:Dictionary)->void:
	var f:Dictionary=s.fight
	f.hp=hit.hp
	if hit.has("repeat_hand"):f.repeat_hand=hit.repeat_hand
	else:f.erase("repeat_hand")
	f.effect=hit.effect
	f.marked=hit.marked
	Elements.commit(s,hit)
	Elites.commit(s,hit)
	Intents.commit(s,hit)
	if f.effect:s.stats.counters[f.effect]+=1
	if hit.cursed:s.stats.hex_hits+=1
	if f.stun:f.spent=true
	f.stun=false
	f.block=hit.block
	f.tax+=hit.tax
	f.turn+=1
	if f.hp[f.pick]<=0 and f.hp.max()>0:f.pick=f.hp.find(f.hp.max())

static func penalty(s:Dictionary)->void:
	# Return lost bank only to surviving enemies. Never resurrect a dead ally.
	var f:Dictionary=s.fight
	if f.hp.size()==1:
		f.hp[0]=minus(s.target,s.bank)
		return
	var restored:float=minus(s.target,s.bank)
	var living:=0.0
	for i in f.hp.size():
		if f.hp[i]>0:living=P.add(living,f.maxhp[i])
	if restored>living:
		restored=living
		s.bank=minus(s.target,living)
	for i in f.hp.size():
		if f.hp[i]>0:
			var partner:float=f.hp[1-i]
			f.hp[i]=minf(f.maxhp[i],minus(restored,partner))
