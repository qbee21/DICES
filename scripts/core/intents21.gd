extends RefCounted

const P=preload("res://scripts/core/numbers.gd")
const Boss=preload("res://scripts/core/bosses.gd")
const SOLO=["mage21","brute21","chemist21"]
const POISON_MULT=.75
const RAGE_THRESHOLD=.12

# A fixed rotation per key leaves route, reward and dice streams untouched.
static func decorate(s:Dictionary,node:Dictionary,depth:int)->void:
	if depth<3 or s.mode==3:return
	if node.type=="fight":
		var offset:=(str(s.key)+"/solo21").sha256_text().left(8).hex_to_int()
		var ordinal:=depth-1-floori(depth/5.)
		node.art=SOLO[(ordinal+offset)%SOLO.size()]
	elif node.type=="pack" and depth>=6 and depth%5==4:
		node.art="necro21"

static func threshold(s:Dictionary)->float:
	return maxf(1.,floor(P.mul(s.target,RAGE_THRESHOLD)))

static func theft(s:Dictionary)->int:
	return 3 if s.stage>=6 else 2

static func iced(f:Dictionary,i:int)->bool:
	return i>=0 and f.get("effect","")=="ice17" and (i==f.marked or i==f.get("extra21",-1))

static func poisoned(f:Dictionary,p:Dictionary)->bool:
	return f.effect=="poison21" and f.marked>=0 and bool(p.get("mask",0)&(1<<f.marked))

# The name describes the move announced before rolling. Only the returned
# forecast is changed. All mutations of fight state happen on commit.
static func apply(s:Dictionary,p:Dictionary,hit:Dictionary,silent:bool)->void:
	var f:Dictionary=s.fight
	var art:String=s.route.art
	if silent or hit.hp.max()<=0:return
	var move:=""
	var stop:=false
	match art:
		"mage21":
			move="freeze21"
			stop=Boss.has_face(p,5)
			if not stop:
				hit.effect="ice17"
				hit.marked=Boss.slot(s)
				hit.extra21=(hit.marked+2)%(4 if s.rule==2 else s.dice.size())
		"chemist21":
			move="poison21"
			stop=hit.hand>=4
			if not stop:
				hit.effect=move
				hit.marked=Boss.slot(s)
		"brute21":
			move="fury21"
			stop=hit.damage>=threshold(s)
			if not stop:
				hit.block=floor(P.mul(s.target,.12 if f.get("angry21",false) else .06))
		"necro21":
			if f.get("raised21",false) or f.hp[0]<=0:return
			move="revive21"
			stop=hit.hp[0]<=0
			if not stop and hit.hp[1]<=0 and f.hp[1]>0:
				var amount:=maxf(1.,floor(P.mul(f.maxhp[1],.25)))
				hit.heal=amount
				hit.hp[1]=amount
				hit.bank=hit.bank-amount if hit.bank<P.LIMIT else P.mul(hit.bank,1.-pow(10.,P.exponent(amount)-P.exponent(hit.bank)))
				hit.revived21=1
			elif not stop:hit.wait21=true
		"pack":
			if f.hp[0]<=0:return
			move="snatch21"
			stop=hit.hp[0]<=0 or hit.hand in [3,6]
			hit.tax=0 if stop else theft(s)
		"boss4":
			if f.last_hand<0:return
			move="copy21"
			stop=hit.hand>=0 and hit.hand!=f.last_hand
			if hit.hand<0:hit.wait21=true
			elif not stop:
				hit.copy21=floor(P.mul(s.target,.05))
				hit.block=P.add(hit.block,hit.copy21)
		"fight":
			if f.turn>0:return
			move="raid21"
			stop=hit.hand>=2
		_:
			return
	hit.intent21=move
	hit.interrupt21=stop
	if not stop and not hit.get("wait21",false):
		hit.move21=move

static func commit(s:Dictionary,hit:Dictionary)->void:
	var f:Dictionary=s.fight
	if hit.get("revived21",-1)==1:f.raised21=true
	if s.route.art=="brute21":f.angry21=hit.get("move21","")=="fury21"
	if hit.has("extra21"):f.extra21=hit.extra21
	else:f.erase("extra21")
