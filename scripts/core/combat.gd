extends RefCounted
const D=preload("res://scripts/core/data.gd")
const P=preload("res://scripts/core/numbers.gd")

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
	s.fight={"second":false,"effect":"","marked":-1,"last_hand":-1,"turn":0,"pick":0,"block":0.0,"tax":0,"mask":0,"flip":-1,"cast":[],"aim":0,
		"hp":[cap,minus(s.target,cap)] if pack else [s.target],"stun":false,"spent":false,"trades":0,"reflected":false,"orders":0,"exchanged":false,"wager":-1,"prize":0,"cleared":0}
	s.fight.maxhp=s.fight.hp.duplicate()
	Elites.enter(s)
	if s.route.type=="boss":
		s.stats.bosses+=1
		prepare(s)
	if s.route.elite:s.stats.elites+=1

static func minus(a:float,b:float)->float:
	if b>=a:return 0.0
	if b<=0:return a
	if a<P.LIMIT:return a-b
	return P.mul(a,1.0-pow(10.0,P.exponent(b)-P.exponent(a)))

static func prepare(s:Dictionary)->void:
	var f:Dictionary=s.fight
	var v:=6 if f.turn==0 else D.rand(s,"foe",6)+1
	var b:=v%6+1
	var c:=(v+2)%6+1
	f.cast=[v,b,c] if f.turn%2==0 else [v,v,b]
	if f.turn==0:f.cast=[6,2,4]
	if f.second and f.turn%2:
		# Ice attacks form triples. Hex attacks bait an ill-chosen flip.
		f.cast=[v,v,v] if Boss.MOVES[s.route.art][0]=="ice17" else [v,v,7-v]
	f.aim=v
	f.mask=0
	f.flip=-1

# Survival has no next turn on the last try. Match one visible boss die instead.
static func final_duel(s:Dictionary)->bool:
	return s.mode==3 and s.route.type=="boss" and s.tries==1 and s.bank<s.target

static func matches_face(p:Dictionary,value:int)->bool:
	return Boss.has_face(p,value)

static func command(s:Dictionary,what:String,i:int)->bool:
	if s.phase!="round" or s.bank>=s.target:return false
	var f:Dictionary=s.fight
	if what=="wager":
		if not final_duel(s) or i<0 or i>2:return false
		f.wager=-1 if f.wager==i else i
		return true
	if what=="target":
		if i<0 or i>=f.hp.size() or f.hp[i]<=0:return false
		f.pick=i
		return true
	if what=="jam":
		if s.tries<=1 or f.spent or s.side.rerolls<2 or 64 not in D.relics(s):return false
		f.stun=not f.stun
		return true
	if s.route.type!="boss" or i<0 or i>2 or s.tries<=1:return false
	if what=="pin" and f.turn%2==0 and i>0:
		f.mask^=1<<i
	elif what=="flip" and f.turn%2==1 and s.flips>0:
		f.flip=-1 if f.flip==i else i
	else:return false
	return true

static func intent(s:Dictionary)->Dictionary:
	var f:Dictionary=s.fight
	var out:Array=f.cast.duplicate()
	var charge:=0
	var rank:=0
	if out and s.tries>1 and s.bank<s.target:
		if f.turn%2==0:
			for i in [1,2]:
				if not f.mask&(1<<i):
					out[i]=f.aim
					charge+=1
		elif f.flip>=0:out[f.flip]=7-out[f.flip]
		else:charge=1
		rank=2 if out.count(out[0])==3 else (1 if out[0]==out[1] or out[0]==out[2] or out[1]==out[2] else 0)
	return {"out":out,"charge":charge,"rank":rank}

static func guard(s:Dictionary,rank:int)->float:
	var rate:float=D.balance.shield_rate*rank
	match s.route.art:
		"glass14":rate=.16*rank
		"hound14":rate=.12*rank
		"shade14":rate=.14*rank
		"boss2":rate+=0.05*rank
		"boss4":rate+=0.04*rank*mini(3,s.fight.turn+1)
		"pack","medics","sappers","necro21":rate=D.balance.guard_rate
	return floor(P.mul(s.target,rate))

static func after_third(s:Dictionary,bank:float,ids:Array)->float:
	var keep:=0.5 if s.rule==5 else (0.85 if 39 in ids else 0.7)
	return floor(P.mul(bank,keep)+0.0000001)

static func order_hand(s:Dictionary)->int:
	return Boss.order_hand(s)

static func preview(s:Dictionary,total:float,p:Dictionary)->Dictionary:
	var f:Dictionary=s.fight
	var ids:=D.relics(s)
	var plan:=intent(s)
	if s.get("wager26",false):total=P.mul(total,2.)
	var value:float=floor(P.mul(total,Intents.POISON_MULT)) if Intents.poisoned(f,p) else total
	var hand:int=p.get("id",-1)
	var repeated:bool=s.route.art=="shade14" and hand>=0 and hand==f.last_hand
	if repeated:value=floor(P.mul(value,.5))
	var matched:int=-1
	if final_duel(s) and f.wager>=0 and matches_face(p,f.cast[f.wager]):
		matched=f.wager
		if matched==0:value=floor(P.mul(total,1.+D.balance.duel_bonus)+.000001)
	var elemental:Dictionary=Elements.plan(s,ids) if hand>=0 and (s.get("elements22",[]) or s.series>=Elements.MAX_SERIES) else {}
	if elemental:value=Elements.boost(value,elemental.bonus)
	var metal:=Res19.tier(p,Res19.Group.METAL)
	var bypass:bool=metal==5 or (65 in ids and hand>=7) or (108 in ids and s.series>0 and hand in [2,3])
	if plan.charge:value=floor(P.mul(value,1+plan.charge*D.balance.focus_rate)+0.000001)
	var guard26:=Heat.guard_percent(Heat.value(s))
	if guard26:value=floor(P.mul(value,(100-guard26)*.01)+.000001)
	var cracked:bool=not bypass and f.block>0 and value>0 and 74 in s.stats.trophies
	var barrier:float=floor(P.mul(f.block,.5)) if cracked else f.block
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
	var no_reply:bool=s.bank>=s.target or f.stun or (63 in ids and p.get("id",-1)==5) or s.tries<=1
	var answer:=0.0
	var tax:=0
	var loss:=minus(before_penalty,bank)
	var heal:=0.0
	var echo:=0.0
	var timed:bool=s.route.art=="boss2" and matches_face(p,f.aim)
	var bounty:=int(D.balance.order_chips) if s.route.art=="boss3" and p.get("id",-1)==order_hand(s) else 0
	if not no_reply and hp.max()>0:
		match s.route.type:
			"boss":
				answer=guard(s,plan.rank)
				match s.route.art:
					"raven14":
						if not matches_face(p,1):tax=plan.rank
					"glass14":
						if hand>=0 and not (matches_face(p,1) or matches_face(p,3) or matches_face(p,5)):answer=0.
					"hound14":
						if plan.rank and hand not in [3,5,6,7,8]:tax=3
				if timed:answer=floor(P.mul(s.target,D.balance.shield_rate*plan.rank))
				if s.route.art=="boss3":tax=plan.rank
				if s.route.art=="boss4" and plan.rank and not f.reflected and damage>0:
					echo=floor(minf(P.mul(damage,.5),P.mul(s.target,D.balance.echo_cap)))
					answer=P.add(answer,echo)
			"pack":
				if hp[1]>0:answer=guard(s,1)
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
						if hand<4:answer=floor(P.mul(s.target,.09))
					"moth14":
						if not matches_face(p,5):tax=2
					"lynx14":
						if s.series<1:answer=floor(P.mul(s.target,.12))
					_:
						if hand<3:answer=floor(P.mul(s.target,.06))
	var second:bool=s.route.type=="boss" and Boss.second(s,hp[0])
	var effect:=""
	if not no_reply and hp.max()>0 and (s.route.type=="boss" or s.route.elite):
		effect=Boss.counter(s,p,plan.rank,second)
	var marked:=Boss.slot(s) if effect else -1
	var win:bool=bank>=s.target
	var prize:=int(D.balance.duel_chips) if win and matched==1 else 0
	var cleared:=1 if win and matched==2 and marks>0 else 0
	marks-=cleared
	var hit:={"second":second,"effect":effect,"marked":marked,"cursed":cursed,"hand":hand,"repeated":repeated,"echo":echo,"timed":timed,"bounty":bounty,"cracked":cracked,"barrier":barrier,"matched":matched,"prize":prize,"cleared":cleared,"damage":damage,"bank":bank,"marks":marks,"loss":loss,"heal":heal,"hp":hp,"block":answer,"tax":tax,"plan":plan,"pierce":bypass}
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
	if hit.second and not f.second:
		f.second=true
		s.stats.phases+=1
	f.effect=hit.effect
	f.marked=hit.marked
	Elements.commit(s,hit)
	Elites.commit(s,hit)
	Intents.commit(s,hit)
	if f.effect:s.stats.counters[f.effect]+=1
	if hit.cursed:s.stats.hex_hits+=1
	if hit.hand>=0:f.last_hand=hit.hand
	if hit.echo:f.reflected=true
	f.orders+=hit.bounty
	f.prize=hit.prize
	f.cleared=hit.cleared
	if f.flip>=0 and s.tries>1:s.flips-=1
	if f.stun:f.spent=true
	f.stun=false
	f.block=hit.block
	f.tax+=hit.tax
	f.turn+=1
	if f.hp[f.pick]<=0 and f.hp.max()>0:f.pick=f.hp.find(f.hp.max())
	if s.route.type=="boss" and f.hp.max()>0 and s.tries>1:prepare(s)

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
