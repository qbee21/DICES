extends RefCounted
const D=preload("res://scripts/core/data.gd")
const P=preload("res://scripts/core/numbers.gd")

# Effect, minimum enemy rank, and the face that cancels it. Zero uses a hand condition.
const MOVES={
	"boss1":["ice17",2,6], "boss2":["ice17",1,-1],
	"boss3":["hex17",1,0], "boss4":["hex17",2,0],
	"raven14":["hex17",1,1], "glass14":["ice17",1,0],
	"hound14":["ice17",2,0], "shade14":["hex17",1,0],
	"winter17":["ice17",1,5], "oracle17":["hex17",1,0],
}
const HIDDEN={"crypt14":"oracle17","tower14":"winter17"}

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

static func second(s:Dictionary,left:float)->bool:
	return left>0. and (s.fight.second or left<=P.mul(s.target,D.balance.phase_hp) or s.fight.turn>=1)

static func counter(s:Dictionary,p:Dictionary,rank:int,next_phase:bool)->String:
	var art:String=s.route.art
	var hand:int=p.get("id",-1)
	if hand<0:return ""
	if art=="warden14" and hand<4:return "ice17"
	if art=="moth14" and not has_face(p,5):return "hex17"
	if not MOVES.has(art) or not (next_phase or s.route.get("hidden",false)):return ""
	var move:Array=MOVES[art]
	if rank<move[1]:return ""
	var safe:int=s.fight.aim if move[2]<0 else move[2]
	if safe and has_face(p,safe):return ""
	match art:
		"boss3":
			if hand==order_hand(s):return ""
		"boss4":
			if s.series>0:return ""
		"glass14":
			if not (has_face(p,1) or has_face(p,3) or has_face(p,5)):return ""
		"hound14":
			if hand in [3,5,6,7,8]:return ""
		"shade14":
			if hand!=s.fight.last_hand:return ""
		"oracle17":
			if hand>=4:return ""
	return move[0]

static func order_hand(s:Dictionary)->int:
	return [4,3,6][s.fight.turn%3]

static func has_face(p:Dictionary,value:int)->bool:
	if not p.has("resolved"):return false
	for i in p.resolved.size():
		if p.mask&(1<<i) and p.resolved[i]==value:return true
	return false

static func slot(s:Dictionary)->int:
	return (s.fight.turn+maxi(0,s.fight.aim-1)+s.stage)%(4 if s.rule==2 else s.dice.size())

static func clear_mark(f:Dictionary)->void:
	f.erase("extra21")
	f.marked=-1
	f.effect=""
