extends RefCounted
const D=preload("res://scripts/core/data.gd")
const P=preload("res://scripts/core/numbers.gd")
const K=preload("res://scripts/core/perks.gd")
const Heat=preload("res://scripts/core/heat26.gd")
const LAST=144
const CURSES=[91,92,93,98,110,112]

static func charges(s:Dictionary,ids:Array)->int:
	return int(51 in ids)+int(89 in ids)-s.sleights

static func bonus(s:Dictionary,rid:int)->int:
	return int(D.balance.rank_pct)*(s.ranks.get(rid,1)-1)

static func add(rel:Array,trace:Array,key:String,col:int,amount:float)->void:
	if col==2:rel[2]=P.mul(rel[2],amount)
	else:rel[col]+=amount
	trace.append([key,col,amount])

static func score(s:Dictionary,id:int,ids:Array,rel:Array,trace:Array,fire:int,cursed:bool,counts:Array,etched:int,indices:Array=[])->void:
	var sleight:bool=s.cheated or s.fight.get("trades",0)>0
	for rid in ids:
		var key:="r"+str(rid)
		if s.ranks.has(rid):add(rel,trace,key,2,1.0+bonus(s,rid)*.01)
		match rid:
			78:
				if s.hot:add(rel,trace,key,1,3*mini(3,s.hot))
			79:
				if s.series==2:add(rel,trace,key,0,30)
			80:
				if s.bolts:add(rel,trace,key,0,18*s.bolts)
			82:
				if s.chips>=8:add(rel,trace,key,1,mini(5,int(s.chips/8.)))
			84:
				if fire:add(rel,trace,key,1,3*fire)
			85:
				if s.hot or fire:add(rel,trace,key,2,1.45)
			86:
				if id<=1:add(rel,trace,key,0,25)
			88:
				if sleight:add(rel,trace,key,1,5)
			90:
				if s.bolts>=2 or cursed:add(rel,trace,key,0,60)
			91:add(rel,trace,key,2,1.7)
			92:add(rel,trace,key,2,1.85 if s.series else .65)
			93:add(rel,trace,key,2,1.8)
			141:
				if Heat.full(s):add(rel,trace,key,2,3.)
			143:
				var heat:=Heat.value(s)
				if heat:add(rel,trace,key,2,1.+.2*heat)
	if ids and ids.back()>=114 and indices:score_materials(s,id,ids,rel,trace,indices)
	if ids and ids.back()>=94:score_sets(s,id,ids,rel,trace,counts,etched)
	if ids.size()<2:return
	if s.series>=3 and K.has_set(ids,3):add(rel,trace,"y4",2,2. if s.risk>=2 else 1.5)
	if s.bolts and K.has_set(ids,4):add(rel,trace,"y5",1,5*s.bolts)
	if s.chips>=16 and K.has_set(ids,5):add(rel,trace,"y6",0,35)
	if fire>=2 and K.has_set(ids,6):add(rel,trace,"y7",2,1.6)
	if id<=1 and K.has_set(ids,7):add(rel,trace,"y8",1,6)
	if sleight and K.has_set(ids,8):add(rel,trace,"y9",2,1.5)
	if (cursed or s.bolts>=2) and K.has_set(ids,9):add(rel,trace,"y10",2,1.8)

# These effects read the candidate hand, including any substituted faces.
# Changes to the wallet, attempts or deferred points only happen on commit.
static func score_sets(s:Dictionary,id:int,ids:Array,rel:Array,trace:Array,counts:Array,etched:int)->void:
	var pair:=id in [2,3]
	var mixed:bool=counts[1]>0 and counts[6]>0
	var shield:bool=s.fight.get("block",0)>0
	var fresh:bool=not s.round_hands[id]
	var kinds:int=9-s.round_hands.count(0)
	for rid in ids:
		if rid<94:continue
		var key:="r"+str(rid)
		match rid:
			96:
				if s.greed:add(rel,trace,key,2,1.+s.greed*D.balance.greed_pct*.01)
			98:
				if s.pact:add(rel,trace,key,2,4.)
			99:
				if s.tries==1:add(rel,trace,key,0,60.)
			101:
				if mixed:add(rel,trace,key,1,8.)
			103:
				if pair and s.series:add(rel,trace,key,1,6.)
			104:
				if id==5:add(rel,trace,key,2,2.2)
			106:
				if fresh and s.banks:add(rel,trace,key,2,1.8)
			107:
				if kinds:add(rel,trace,key,1,2*kinds)
			109:
				if shield:add(rel,trace,key,1,8.)
			110:add(rel,trace,key,2,2.3 if etched else .65)
			111:
				if etched:add(rel,trace,key,0,24*etched)
			112:add(rel,trace,key,2,2.5 if s.chips>=2 else .6)
			113:
				if s.chips<=4:add(rel,trace,key,1,7.)
	if ids.size()<2:return
	if s.hot and K.has_set(ids,10):add(rel,trace,"y11",1,5.)
	if s.greed and K.has_set(ids,11):add(rel,trace,"y12",0,15*s.greed)
	if s.pact and s.tries==1 and K.has_set(ids,12):add(rel,trace,"y13",2,1.5)
	if (counts[1] or counts[6]) and K.has_set(ids,13):add(rel,trace,"y14",0,30.)
	if pair and K.has_set(ids,14):add(rel,trace,"y15",2,2. if id==3 else 1.5)
	if id==5 and K.has_set(ids,15):add(rel,trace,"y16",1,10.)
	if fresh and kinds>=2 and K.has_set(ids,16):add(rel,trace,"y17",0,100.)
	if shield and s.series and K.has_set(ids,17):add(rel,trace,"y18",0,55.)
	if etched>=2 and K.has_set(ids,18):add(rel,trace,"y19",1,9.)
	if s.chips in [2,3,4] and K.has_set(ids,19):add(rel,trace,"y20",2,1.6)

# Read the candidate only. A flexible value from another candidate must never
# leak into the unused die picked by Event horizon.
static func score_materials(s:Dictionary,id:int,ids:Array,rel:Array,trace:Array,indices:Array)->void:
	var groups:=[0,0,0,0,0,0]
	var traits:={}
	var gems:={}
	var high:=0
	var engraved:=0
	var forged:=0
	var muted:bool=s.rule==7
	for i in indices:
		var d:Dictionary=s.dice[i]
		var family:=D.family(d.trait_id)
		groups[family]+=1
		if not family:continue
		traits[d.trait_id]=true
		if d.fused:forged+=1
		if family==1 and d.etch[s.faces[i]]:engraved+=1
		if family==3:
			gems[s.values[i]]=true
			high=maxi(high,s.values[i])
	var largest:=0
	var variety:=0
	var matches:=0
	for group in range(1,6):
		var count:int=groups[group]
		largest=maxi(largest,count)
		if count:variety+=1
		if count>=2:matches+=1
	var pair:bool=id==2 and not s.round_hands[2]
	var n:=indices.size()
	if 115 in ids and n<s.values.size():
		var victim:=-1
		var value:=0
		for i in s.values.size():
			if i in indices:continue
			var raw:=D.face(s,i,s.faces[i])
			if raw>value:
				victim=i
				value=raw
		add(rel,trace,"r115",0,8*value)
		if not muted and 114 in ids and D.family(s.dice[victim].trait_id)==2:add(rel,trace,"y21",1,7)
	if 116 in ids and s.series:
		add(rel,trace,"r116",2,P.power(1.4,mini(s.series,5)))
		if 117 in ids and s.series>=2 and s.chips<=5:add(rel,trace,"y22",0,45)
	if 119 in ids and s.tries==1:add(rel,trace,"r119",2,3.)
	if 120 in ids and pair:
		add(rel,trace,"r120",2,2.)
		if 121 in ids:add(rel,trace,"y24",0,35)
	if 134 in ids and groups[0]:add(rel,trace,"r134",0,14*groups[0])
	if muted or not variety:return
	if 118 in ids:
		if variety==5:add(rel,trace,"r118",2,3.)
		if 119 in ids and s.tries==1:add(rel,trace,"y23",1,4*variety)
	if 121 in ids and id in [2,3] and largest==n:add(rel,trace,"r121",1,8)
	if 122 in ids and groups[1]:
		add(rel,trace,"r122",0,18*groups[1])
		if 123 in ids and engraved and groups[1]>=2:add(rel,trace,"y25",2,1.6)
	if 123 in ids and engraved:add(rel,trace,"r123",1,5*engraved)
	if 124 in ids and high:add(rel,trace,"r124",1,2*high)
	if 125 in ids and gems.size()>=2:
		add(rel,trace,"r125",2,1.7)
		if 124 in ids:add(rel,trace,"y26",0,50)
	if 126 in ids and s.series and groups[4]:add(rel,trace,"r126",1,4*groups[4])
	if 127 in ids and s.hot and groups[4]:
		add(rel,trace,"r127",2,1.8)
		if 126 in ids and groups[4]>=2:add(rel,trace,"y27",1,6*mini(3,s.hot))
	if 128 in ids and groups[5]:
		if n<s.values.size():add(rel,trace,"r128",0,20*(s.values.size()-n))
		if 129 in ids and groups[5]>=2:add(rel,trace,"y28",1,9)
	if 129 in ids and groups[5] and id in [4,7,8]:add(rel,trace,"r129",2,1.9)
	if 130 in ids and largest>=2:
		add(rel,trace,"r130",1,4*largest)
		if 131 in ids and largest>=3:add(rel,trace,"y29",0,25*largest)
	if 131 in ids and largest==n and n>=3:add(rel,trace,"r131",2,2.1)
	if 132 in ids:
		add(rel,trace,"r132",0,16*variety)
		if 133 in ids and variety>=3:add(rel,trace,"y30",2,1.4)
	if 133 in ids and variety in [3,4]:add(rel,trace,"r133",2,1.65)
	if 135 in ids and forged:add(rel,trace,"r135",1,6*forged)
	if 136 in ids and traits.size()<n-groups[0]:add(rel,trace,"r136",2,1.8)
	if 137 in ids and groups[0]:add(rel,trace,"r137",0,40)
	if 138 in ids and matches>=2:add(rel,trace,"r138",2,2.4)
