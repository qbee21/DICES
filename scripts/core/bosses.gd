extends RefCounted
const D=preload("res://scripts/core/data.gd")
const IDS=["boss1","boss2","boss3","boss4","raven14","glass14","hound14","shade14","winter17","oracle17"]
const HIDDEN={"crypt14":"oracle17","tower14":"winter17"}
const POWERS={
	"boss2":"repeatShield","glass14":"repeatShield",
	"boss3":"hex17","hound14":"hex17","oracle17":"hex17",
	"boss4":"poison21","shade14":"poison21",
}

static func power(diff:int,art:String)->String:
	return str(POWERS.get(art,"ice17")) if D.ascent(diff)>=4 else "ice17"

static func active_block(f:Dictionary,hand:int)->float:
	return f.block if f.get("repeat_hand",hand)==hand else 0.

static func unlock(s:Dictionary)->void:
	var gate:int=s.stage+(5-s.stage%5)
	if not s.endless:gate=mini(gate,s.goal)
	if gate<=s.stage or not s.route.secret in HIDDEN:return
	if not s.seals.has(gate):s.seals[gate]=[]
	var art:String=HIDDEN[s.route.secret]
	if not art in s.seals[gate]:s.seals[gate].append(art)

static func hidden(s:Dictionary,node:Dictionary,depth:int,art:String)->Dictionary:
	if node.type!="boss" or not art in HIDDEN.values() or not art in s.seals.get(depth,[]):return {}
	var other:=node.duplicate()
	other.art=art
	other.hidden=true
	return other

static func frozen_mask(s:Dictionary)->int:
	if s.fight.get("effect","")!="ice17" or s.route.type!="boss":return 0
	return 1<<s.fight.marked

static func has_face(p:Dictionary,value:int)->bool:
	if not p.has("resolved"):return false
	for i in p.resolved.size():
		if p.mask&(1<<i) and p.resolved[i]==value:return true
	return false

static func slot(s:Dictionary)->int:
	var count:int=4 if s.rule==2 else s.dice.size()
	if s.route.type=="boss":
		# Chapter ends usually fall on a multiple of five. Vary the slot without a draw.
		var key:String=s.key+"/ice/"+str(s.stage)
		return key.sha256_text().left(8).hex_to_int()%count
	return (s.fight.turn+s.stage)%count

static func clear_mark(f:Dictionary)->void:
	f.erase("extra21")
	if f.erase("repeat_hand"):f.block=0.
	f.marked=-1
	f.effect=""
