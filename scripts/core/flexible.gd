extends RefCounted
# Build legal ordered hands once. A wildcard only tests matching hands, never
# the cartesian product of the faces of unrelated dice outside a scoring mask.
static var patterns:Dictionary={}
static func prepare()->void:
	if patterns:return
	patterns={1:[],2:[],3:[],4:[],5:[]}
	for n in range(1,6):
		for k in int(pow(6,n)):
			var row:=[]
			var counts:={}
			var high:=0
			var key:=k
			for i in n:
				var v:=key%6+1
				key=int(key/6.0)
				row.append(v)
				counts[v]=counts.get(v,0)+1
				high=maxi(high,counts[v])
			var id:=-1
			if high==n:id=[-1,0,2,4,7,8][n]
			if n==1:id=0 if row[0]==1 else (1 if row[0]==5 else -1)
			if counts.size()==2 and n==4 and high==2:id=3
			if counts.size()==2 and n==5 and high==3:id=6
			if counts.size()==5:id=5
			if id>=0:patterns[n].append([row,id,counts.has(1) and counts.has(6)])

static func choices(s:Dictionary,ids:Array)->Array:
	var options:=[]
	var any:=false
	for i in s.values.size():
		var v:int=s.values[i]
		var bits:=1<<v
		if i==s.joker or s.dice[i].etch[s.faces[i]] in [5,10]:
			bits=126
			any=true
		elif 52 in ids and v==6:
			bits|=2
			any=true
		elif 100 in ids and v==1:
			bits|=64
			any=true
		options.append(bits)
	return options if any else []
