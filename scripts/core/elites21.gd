extends RefCounted

const P=preload("res://scripts/core/numbers.gd")
const Boss=preload("res://scripts/core/bosses.gd")

const AFFIXES=["armor21","greed21","rage21","curse21","immortal21"]
const GREED_REWARD=5
const GREED_TAX=2
const ARMOR_RATE=.12
const RAGE_RATE=.03
const RAGE_LIMIT=3
const REVIVE_RATE=.25

static func decorate(s:Dictionary,node:Dictionary,depth:int)->void:
	if not node.elite or depth<6:return
	# Both lanes share an offset so a fork never offers the same affix twice.
	var key:String=s.key+"/elite21/"+str(depth)
	var offset:=key.sha256_text().left(8).hex_to_int()
	node.affix21="armor21" if s.mode==3 else AFFIXES[(offset+node.lane)%AFFIXES.size()]

static func enter(s:Dictionary)->void:
	if not s.route.get("elite",false):return
	match s.route.get("affix21",""):
		"armor21":s.fight.block=floor(P.mul(s.target,ARMOR_RATE))
		"rage21":s.fight.rage21=0
		"immortal21":s.fight.revived21=false

# Only the outgoing forecast is writable. Never roll a die in a preview.
static func apply(s:Dictionary,p:Dictionary,hit:Dictionary,no_reply:bool)->void:
	if no_reply or not s.route.get("elite",false):return
	var affix:String=s.route.get("affix21","")
	if hit.hp[0]<=0:
		if affix=="immortal21" and not s.fight.get("revived21",false) and s.fight.hp[0]>0:
			var hp:=maxf(1.,floor(P.mul(s.target,REVIVE_RATE)))
			hit.hp[0]=hp
			hit.bank=s.target-hp if s.target<P.LIMIT else P.mul(s.target,1.-REVIVE_RATE)
			hit.revived21=0
		return
	match affix:
		"greed21":hit.tax+=GREED_TAX
		"rage21":
			if hit.damage>0:
				hit.rage21=mini(RAGE_LIMIT,s.fight.get("rage21",0)+1)
				hit.block=P.add(hit.block,floor(P.mul(s.target,RAGE_RATE*hit.rage21)+.000001))
		"curse21":
			if hit.hand>=0 and not hit.effect and not Boss.has_face(p,1):
				var key:String=s.key+"/curse21/"+str(s.stage)+"/"+str(s.fight.turn)
				hit.effect="hex17"
				hit.marked=key.sha256_text().left(8).hex_to_int()%(4 if s.rule==2 else s.dice.size())

static func commit(s:Dictionary,hit:Dictionary)->void:
	if not s.route.get("elite",false):return
	if hit.has("rage21"):s.fight.rage21=hit.rage21
	if hit.get("revived21",-1)==0:s.fight.revived21=true
