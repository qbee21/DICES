extends RefCounted

const Market=preload("res://scripts/core/market.gd")
const Rooms=preload("res://scripts/core/rooms.gd")
const DataRef=preload("res://scripts/core/data.gd")
const SUPPORTED=["kit","m","face","points","body","etch","value","multi"]

# Never apply an offer to the live run or draw an item from a shop stream.
static func change(s:Dictionary,offer:Dictionary,die:int,face:int,value:int,choice:int)->Dictionary:
	if die not in range(5):return {}
	if offer.kind=="forge":
		if s.phase!="room" or s.free!="forge" or s.event.done:return {}
		var forge:=s.duplicate(true)
		return forge if Rooms.act(forge,0,0,die,0) else {}
	if offer.kind not in SUPPORTED:return {}
	var id:int=offer.id
	if offer.kind=="kit":
		if choice not in range(offer.choices.size()):return {}
		id=offer.choices[choice]
	var shadow:=s.duplicate(true)
	return shadow if Market.upgrade(shadow,offer.kind,id,die,face,value,0,0) else {}

# Physical sides are equiprobable. Mirrors, wildcards, exchanges and copied results
# can still alter the value that ultimately scores.
static func sides(s:Dictionary,die:int)->Array:
	var values:=[]
	for i in 6:values.append(DataRef.face(s,die,i))
	return values

static func details(s:Dictionary,die:int,side:int)->Dictionary:
	var d:Dictionary=s.dice[die]
	var v:=DataRef.face(s,die,side)
	var mark:int=d.etch[side]
	var points:int=(0 if mark==9 else v)+d.points+d.bonus[side]+s.cost[v]+(25 if mark==10 else 0)
	return {"value":v,"points":points,"extra":d.mult[side]+s.plus[v]+(3 if mark==2 else 0),"mark":mark}
