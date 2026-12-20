extends RefCounted

# Finishers run on the presentation clock, never Engine.time_scale or the run's RNG.
const P=preload("res://scripts/core/numbers.gd")
const Boss=preload("res://scripts/core/bosses.gd")
const Foley=preload("res://scripts/audio/foley.gd")
const GOLD=Color("ffcc5e")
const FROST=Color("8eedff")
const VIOLET=Color("da9eff")

static func overkill(old:Dictionary,hit:Dictionary)->bool:
	if hit.hand<0 or hit.hp.max()>0.:return false
	var left:=0.
	for hp in old.hp:left=P.add(left,hp)
	return left>0. and hit.damage>=P.mul(left,1.5)

static func dramatic(art:String,old:Dictionary,hit:Dictionary)->bool:
	return hit.hand>=0 and hit.hp.max()<=0. and (art in Boss.MOVES or overkill(old,hit))

static func duration(seconds:float,mode:int,art:String,old:Dictionary,hit:Dictionary,particles:bool=true)->float:
	if seconds<=0. or mode not in [0,3] or not particles or not dramatic(art,old,hit):return seconds
	return maxf(seconds,1.52 if mode==3 else .60)

static func break_kind(art:String,slot:int,team:bool)->int:
	if art in ["winter17","glass14","boss4","mage21"]:return Foley.Break.ICE
	if (team and slot==1) or art in ["boss1","boss2","boss3","warden14","brute21"]:return Foley.Break.METAL
	return Foley.Break.WOOD

# A brief hold at contact, then a continuous catch-up to the original end time.
static func clock(t:float)->float:
	if t<.32:return t
	if t<.39:return .32+.16*(t-.32)
	return lerpf(.3312,1.,(t-.39)/.61)

static func rise(t:float,from_zero:bool)->float:
	var low:=0. if from_zero else 1.-smoothstep(.42,.60,t)
	return low+smoothstep(.60,.82,t)

# The floor is relative to each piece's starting height. End at rest after one bounce.
static func arc(t:float,velocity:float,floor_y:float)->float:
	const G:=32.
	var impact:=sqrt(velocity*velocity-2.*G*floor_y)
	var after:=t-(velocity+impact)/G
	if after<=0.:return velocity*t-.5*G*t*t
	return floor_y+maxf(0.,impact*.31*after-.5*G*after*after)

# Each mesh batch gets temporary transforms. The original resource is never
# edited, so skipping can restore the model in a single pass.
class Chunk:
	var batch:MultiMesh
	var node:Node3D
	var id:int
	var home:Transform3D
	var velocity:Vector3
	var axis:Vector3
	var spin:float

	func pose(t:float,y:float)->void:
		var offset:=Vector3(velocity.x*t,y,velocity.z*t)
		var shrink:=(1.-.27*smoothstep(.08,.38,t))*(1.-.999*smoothstep(.72,1.,t))
		var rotation:=Basis(axis,spin*t)
		var pose_now:=Transform3D((rotation*home.basis).scaled(Vector3.ONE*shrink),home.origin+offset)
		if batch:batch.set_instance_transform(id,pose_now)
		else:node.transform=pose_now

var chunks:Array[Chunk]=[]
var old_batches:Dictionary={}
var force:=1.
var spread:=1.

func add_part(home:Transform3D,batch:MultiMesh,id:int,node:Node3D=null)->void:
	var part:=Chunk.new()
	part.home=home
	part.batch=batch
	part.id=id
	part.node=node
	var n:=chunks.size()
	var a:=2.399963*n
	var dir:=Vector3(sin(a),0,cos(a))
	var sideways:=clampf(home.origin.x*2.+dir.x*2.7,-3.85,3.85)
	part.velocity=Vector3(sideways*spread,3.1+(n%7)*.71,dir.z*3.3)*force
	part.axis=(dir+Vector3.UP*.44).normalized()
	part.spin=(3.1+.77*(n%9))*(-1. if n%2 else 1.)
	chunks.append(part)

func split(pawn:Node3D,team:bool,excess:bool)->void:
	force=1.18 if excess else 1.
	spread=.53 if team else 1.
	for node in pawn.get_children():
		if node is MultiMeshInstance3D:
			var src:MultiMesh=node.multimesh
			var pieces:Array[Transform3D]=[]
			for j in src.instance_count:
				var home:=src.get_instance_transform(j)
				var size:=home.basis.get_scale()
				if minf(size.x,minf(size.y,size.z))>1.65:
					# Split the solid central die along three planes.
					for k in 8:
						var corner:=Vector3(1 if k&1 else -1,1 if k&2 else -1,1 if k&4 else -1)
						pieces.append(home*Transform3D(Basis.from_scale(Vector3.ONE*.5),corner*.25))
				else:pieces.append(home)
			var temp:=MultiMesh.new()
			temp.transform_format=MultiMesh.TRANSFORM_3D
			temp.mesh=src.mesh
			temp.instance_count=pieces.size()
			for j in pieces.size():add_part(pieces[j],temp,j)
			old_batches[node]=src
			node.multimesh=temp
		elif node is Node3D:
			# Hands stay assembled as they tumble away from the torso.
			add_part(node.transform,null,0,node)

func pose(t:float)->void:
	for piece in chunks:piece.pose(t,arc(t,piece.velocity.y,-2.36-piece.home.origin.y))

func reset()->void:
	for node in old_batches:node.multimesh=old_batches[node]
	for piece in chunks:
		if piece.node:piece.node.transform=piece.home
	chunks.clear()
	old_batches.clear()

# 2D portrait fragments and the chips share the same damped flight as 3D pieces.
static func scatter(ink:Node2D,center:Vector2,t:float,kind:String,excess:bool,flat:bool,team:bool)->void:
	if t<=0. or t>=1.:return
	var boss:=kind in Boss.MOVES
	var color:=GOLD
	if kind in ["winter17","mage21","glass14"]:color=FROST
	elif kind in ["boss4","oracle17","shade14"]:color=VIOLET
	var fade:=1.-smoothstep(.72,1.,t)
	var width:=.61 if team else 1.
	var count:=12 if kind=="boss3" else (8 if boss or excess else 4)
	if flat:
		for i in 12:
			var a:=i*2.399963
			var offset:=Vector2(sin(a)*width*(43.+213.*t),-57.*arc(t,4.+i%5,-2.7))
			var angle:=a+5.4*t
			ink.draw_set_transform(center+offset,angle,Vector2.ONE*fade)
			ink.draw_rect(Rect2(-13,-12,26,24),color if i%2 else Color("fff3dc"))
			ink.draw_line(Vector2(-10,-8),Vector2(10,-8),Color.WHITE,3.)
		ink.draw_set_transform(Vector2.ZERO)
	for i in count:
		var a:=i*2.399963+.8
		var v:=clampf((t-.034*(i%4))*1.18,0.,1.)
		if v<=0.:continue
		var x:=sin(a)*width*(49.+v*(149.+i%5*21.))
		var y:=-52.*arc(v,5.+i%5,-2.57+cos(a)*.78)
		var scale_x:=.19+.81*absf(cos(a+v*11.))
		var alpha:=fade*smoothstep(0.,.09,v)
		ink.draw_set_transform(center+Vector2(x,y),a+v*3.5,Vector2(scale_x,1.)*alpha)
		ink.draw_circle(Vector2(0,3),18.,Color("683121"),true,-1.,true)
		ink.draw_circle(Vector2.ZERO,17.,GOLD,true,-1.,true)
		ink.draw_arc(Vector2.ZERO,11.,0,TAU,20,Color("be691f"),3.,true)
		for j in 6:
			var dir:=Vector2.from_angle(j*PI/3.)
			ink.draw_line(dir*11.,dir*17.,Color("fff0b8"),4.,true)
	ink.draw_set_transform(Vector2.ZERO)

static func emblem(ink:Node2D,center:Vector2,t:float,kind:String,excess:bool)->void:
	if t<=0. or t>=1.:return
	var fade:=(1.-smoothstep(.42,.91,t))*smoothstep(0.,.125,t)
	if fade<.01:return
	var radius:=112.+72.*t
	var gold:=Color(GOLD,fade)
	var pale:=Color(FROST,fade)
	var purple:=Color(VIOLET,fade)
	if excess:
		for i in 16:
			var dir:=Vector2.from_angle(PI*i/8.)
			var c:=center+dir*(radius+17.)
			ink.draw_line(c,c+dir*(32. if i%2 else 49.)*fade,Color(GOLD,.65*fade),5.,true)
	match kind:
		"boss1":
			# The crown breaks in two down the centre.
			for side in [-1,1]:
				var c:=center+Vector2(side*radius*.5,-98.-51.*t)
				var points:=PackedVector2Array([c+Vector2(-side*42.,0),c+Vector2(-side*18.,-56.),c+Vector2(side*8.,-23.),c+Vector2(side*53.,-46.),c+Vector2(side*40.,0.),c+Vector2(-side*42.,0)])
				ink.draw_polyline(points,gold,7.,true)
				ink.draw_line(c+Vector2(-side*41.,13.),c+Vector2(side*39.,13.),gold,5.,true)
		"boss2":
			ink.draw_arc(center,radius,0.,TAU,64,gold,5.,true)
			for i in 12:
				var dir:=Vector2.from_angle(i*PI/6.)
				ink.draw_line(center+dir*(radius-21.),center+dir*radius,gold,7.,true)
			for hand in [Vector2.UP.rotated(-TAU*t*2.),Vector2.RIGHT.rotated(-TAU*t*.42)*.68]:
				ink.draw_line(center,center+hand*radius*.87,pale,8.,true)
		"boss3":
			for i in 3:
				ink.draw_arc(center,100.+42.*i+24.*t,t*PI+i,t*PI+i+4.4,48,gold,6.,true)
		"winter17","glass14":
			for i in 6:
				var dir:=Vector2.from_angle(i*PI/3.+t*.4)
				var end:=center+dir*radius
				ink.draw_line(center,end,pale,7.,true)
				for side in [-1,1]:ink.draw_line(end-dir*63.,end-dir*21.+dir.orthogonal()*side*42.,pale,5.,true)
		"oracle17":
			for side in [-1,1]:
				var path:=PackedVector2Array()
				for i in 25:
					path.append(center+Vector2((i-12)*radius/12.,sin(PI*i/24.)*radius*.51*side*(1.-t)))
				ink.draw_polyline(path,purple,6.,true)
			ink.draw_arc(center,radius*.32*(1.-t),0.,TAU,40,purple,6.,true)
		"boss4","raven14","hound14","shade14":
			for i in 8:
				var d:=Vector2.from_angle(i*PI/4.+t*.7)
				var point:=center+d*radius
				var wing:=d.orthogonal()*28.
				ink.draw_polyline(PackedVector2Array([point+d*51.,point+wing,point-d*45.,point-wing,point+d*51.]),purple,5.,true)
