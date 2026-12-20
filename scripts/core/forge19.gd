extends RefCounted

const Rooms=preload("res://scripts/core/rooms.gd")
const M=preload("res://scripts/core/market.gd")
enum Op { FUSE, SMELT, ENGRAVE, CLEAN }
const MARKS=[1,2,3,4,5,6,7,8,9,10,11]

# Stable per visit, including after reload. No draw from any gameplay stream.
static func options(s:Dictionary,op:int)->Array:
	if s.phase!="room" or s.free not in ["forge","grandforge"] or s.event.done:return []
	if op==Op.CLEAN:return [0,1,2]
	if op not in [Op.FUSE,Op.SMELT,Op.ENGRAVE]:return []
	var pool:Array=Rooms.FUSIBLE.duplicate() if op==Op.FUSE else (MARKS.duplicate() if op==Op.ENGRAVE else range(1,26))
	var result:=[]
	if op==Op.FUSE:
		result.append(s.event.bonus)
		pool.erase(s.event.bonus)
	var size:=5 if s.free=="grandforge" else 3
	var token:="%s/%s/%s/%s/%s"%[s.key,s.stage,s.free,s.event.bonus,op]
	while result.size()<size:
		var hash_code:=(token+"/"+str(result.size())).sha256_text().left(7).hex_to_int()
		result.append(pool.pop_at(hash_code%pool.size()))
	return result

static func apply(s:Dictionary,op:int,slot:int,side:int,option:int)->bool:
	if slot not in range(5) or side not in range(6):return false
	var choices:=options(s,op)
	if option<0 or option>=choices.size():return false
	var id:int=choices[option]
	var d:Dictionary=s.dice[slot]
	match op:
		Op.FUSE:
			if d.fused or not d.trait_id or id==d.trait_id:return false
			d.fused=id
			s.stats.mods.append(id)
		Op.SMELT:
			if id==d.fused or not M.upgrade(s,"m",id,slot,side,1,0,0):return false
		Op.ENGRAVE:
			if not M.upgrade(s,"etch",id,slot,side,1,0,0):return false
		Op.CLEAN:
			match id:
				0:
					if not d.fused:return false
					d.fused=0
				1:
					if not d.etch[side]:return false
					d.etch[side]=0
				2:
					if not d.trait_id or d.fused:return false
					d.trait_id=0
					d.growth=0
	s.event.done=true
	s.event.pick=option
	s.event.operation=op
	s.stats.forged19+=1
	return true

static func compare(s:Dictionary,op:int,slot:int,side:int,option:int)->Dictionary:
	var copy:=s.duplicate(true)
	return copy if apply(copy,op,slot,side,option) else {}
