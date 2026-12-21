extends RefCounted

# Exact enumeration is bounded by four free dice. Each physical side has weight 1.
# Count legal subsets without evaluating all the score modifiers for each outcome.
const D=preload("res://scripts/core/data.gd")
const K=preload("res://scripts/core/perks.gd")
const C=preload("res://scripts/core/combat.gd")
const FACE={2:1,4:2,8:3,16:4,32:5,64:6}
const COUNT=[0,1,1,2,1,2,2,3,1,2,2,3,2,3,3,4,1,2,2,3,2,3,3,4,2,3,3,4,3,4,4,5]

static func straight(options:Array,index:int,used:int,any_run:bool)->bool:
	if index==5:return true
	var available:int=options[index]&~used
	while available:
		var bit:=available & -available
		available^=bit
		var mask:=used|bit
		if not any_run and mask&2 and mask&64:continue
		if straight(options,index+1,mask,any_run):return true
	return false

# A scoring subset must include at least one newly rolled die. Each bit in
# candidates[v] is a die that can show v, including wild and mirrored faces.
static func legal(options:Array,fresh:int,grade:int,rule:int,any_run:bool)->bool:
	var n:=options.size()
	var candidates:=[0,0,0,0,0,0,0]
	var paired:=[]
	var union:=0
	for i in n:
		var bit:=1<<i
		var values:int=options[i]
		if not grade and bit&fresh and (values&32 or (rule!=1 and values&2)):return true
		union|=values
		while values:
			var face:=values & -values
			values^=face
			var v:int=FACE[face]
			candidates[v]|=bit
	for v in range(1,7):
		var mask:int=candidates[v]
		var count:int=COUNT[mask]
		if count<2:continue
		if mask&fresh and (grade<=1 or count==n or (grade<=3 and count>=3)):return true
		for other in paired:
			var both:int=COUNT[mask|other]
			if both<4 or not ((mask|other)&fresh):continue
			# Four dice can score two pairs. A five-die full house needs a
			# distinct triple and pair, even when their wildcards overlap.
			if n==4 or grade<=2 or (both==5 and maxi(count,COUNT[other])>=3):return true
		paired.append(mask)
	if n<5:return false
	if not any_run and (union&62)!=62 and (union&124)!=124:return false
	return straight(options,0,0,any_run)

static func odds(s:Dictionary,grade:int)->Dictionary:
	var ids:=D.relics(s)
	var free:=[]
	var n:int=s.values.size()
	var held:int=s.held
	var fresh:int=((1<<n)-1)&~held
	if not held or not fresh:return {}
	var source:=-1
	var faces:Array=s.faces.duplicate()
	var raw:Array=s.values.duplicate()
	var opts:Array=[]
	var mirror:=52 in ids
	var reverse:=100 in ids
	var sides:=[]
	for i in n:
		opts.append(0)
		var side:=[]
		for j in 6:side.append(D.face(s,i,j))
		sides.append(side)
		if fresh&(1<<i):free.append(i)
		elif source<0:source=i
	var twin:=-1
	if 58 in ids and not s.twins:
		for j in range(1,n):
			if fresh&(1<<((source+j)%n)):
				twin=(source+j)%n
				break
	var joker:=K.joker_available(s,true,ids)
	var variants:int=free.size() if joker else 1
	var rolls:int=int(pow(6,free.size()))
	var misses:=0
	for k in rolls:
		var row:int=k
		for i in free:
			faces[i]=row%6
			row=int(row/6.)
			raw[i]=sides[i][faces[i]]
		for i in n:
			var effect:int=s.dice[i].etch[faces[i]]
			var v:int=raw[i]
			if effect==3 and fresh&(1<<i):v=raw[(i+1)%n]
			if i==twin:v=raw[source]
			opts[i]=126 if effect==5 or effect==10 else ((1<<v)|(2 if mirror and v==6 else (64 if reverse and v==1 else 0)))
		for pos in variants:
			var idx:int=free[pos]
			var normal:int=opts[idx]
			if joker:opts[idx]=126
			if not legal(opts,fresh,grade,s.rule,s.path[5]==1):misses+=1
			opts[idx]=normal
	return {"misses":misses,"outcomes":rolls*variants}

static func loss(s:Dictionary)->float:
	if s.bolts<2 or not s.bank:return 0.
	var ids:=D.relics(s)
	if s.busts==0 and 20 in ids:return 0.
	var shadow:=s.duplicate()
	shadow.fight=s.fight.duplicate(true)
	shadow.bank=C.after_third(s,s.bank,ids)
	C.penalty(shadow)
	return C.minus(s.bank,shadow.bank)
