extends Node2D
# A transient overlay. The attack and its reply were already resolved in DiceRun.
enum Kind { STANDARD, FIRE, ARC, STEEL, GOLD, VOID, PRECISION, TRICK, WIND }
const PALETTE=["f5e9ce","f26335","459bd8","b2c5d6","f8b62d","a36bd4","52b788","d94343","5db1e8"]
const SETS={"y4":Kind.WIND,"y5":Kind.ARC,"y6":Kind.GOLD,"y7":Kind.FIRE,"y8":Kind.PRECISION,"y9":Kind.TRICK,"y10":Kind.VOID,"y11":Kind.FIRE,"y12":Kind.GOLD,"y13":Kind.VOID,"y14":Kind.TRICK,"y15":Kind.ARC,"y16":Kind.WIND,"y17":Kind.TRICK,"y18":Kind.STEEL,"y19":Kind.PRECISION,"y20":Kind.GOLD,
	"y21":Kind.VOID,"y22":Kind.GOLD,"y23":Kind.FIRE,"y24":Kind.STEEL,"y25":Kind.WIND,
	"y26":Kind.PRECISION,"y27":Kind.ARC,"y28":Kind.VOID,"y29":Kind.STEEL,"y30":Kind.TRICK}
const RELICS={"r64":Kind.WIND,"r78":Kind.WIND,"r79":Kind.WIND,"r80":Kind.ARC,"r82":Kind.GOLD,"r84":Kind.FIRE,"r85":Kind.FIRE,"r86":Kind.PRECISION,"r88":Kind.TRICK,"r90":Kind.VOID,"r91":Kind.VOID}

var kind:=Kind.STANDARD
var from_points:Array[Vector2]=[]
var delays:Array[float]=[]
var goal:=Vector2.ZERO
var progress:=0.
var heavy:=false
var split:=false
var broken:=false
var allow_flash:=true
const INK:=Color("19191d")
var hue:=Color(PALETTE[0])

func start(dice:Array,nodes:Array,hand:Dictionary,target:Vector2,seconds:float,shield_broken:bool,flash:bool,lead:float=0.)->void:
	goal=target
	broken=shield_broken
	allow_flash=flash
	heavy=hand.id>=7
	split=hand.id==6
	var weight:=-1.
	for i in nodes.size():
		if not hand.mask&(1<<i):continue
		from_points.append(nodes[i].position+Vector2(84,84))
		var group:bool=split and hand.resolved.count(hand.resolved[i])==2
		delays.append(.11 if group else 0.)
		var style:int=dice[i].trait_id
		var candidate:=Kind.STANDARD
		if style==23:candidate=Kind.FIRE
		elif style in [3,6,9,16]:candidate=Kind.GOLD
		elif style in [4,8,14,17]:candidate=Kind.STEEL
		elif style in [10,11,18,19,20]:candidate=Kind.ARC
		elif style in [21,24,25]:candidate=Kind.VOID
		elif style in [7,12,13,15,22]:candidate=Kind.PRECISION
		elif style in [1,2,5]:candidate=Kind.WIND
		if candidate!=Kind.STANDARD and hand.pips[i]>weight:
			weight=hand.pips[i]
			kind=candidate
	# Use only the bonuses that actually fired for this hand.
	for entry in hand.get("log",[]):
		var key:String=entry[0]
		if SETS.has(key):
			kind=SETS[key]
			break
		if kind==Kind.STANDARD and RELICS.has(key):kind=RELICS[key]
	hue=Color(PALETTE[kind])
	z_index=15
	var anim:=create_tween()
	if lead>0:anim.tween_interval(lead)
	anim.tween_method(func(t:float):progress=t;queue_redraw(),0.,1.,seconds)
	anim.tween_callback(queue_free)

func attune22(items:Array,plan:Dictionary)->void:
	if not items or not plan:return
	var active:String=items[0]
	if plan.get("arc",0):active="storm22"
	elif plan.dark:active="shade22"
	elif plan.shock:active="ember22"
	kind={"ember22":Kind.FIRE,"storm22":Kind.ARC,"frost22":Kind.WIND,"venom22":Kind.PRECISION,"shade22":Kind.VOID,"mint22":Kind.GOLD}[active]
	hue=Color("b1ed5f" if active=="venom22" else PALETTE[kind])

func _draw()->void:
	for i in from_points.size():
		var u:float=(progress-delays[i])/.34
		if u<0 or u>1.18:continue
		var origin:=from_points[i]
		var side:=(goal-origin).normalized().orthogonal()
		var end:=goal+side*(12 if delays[i] else -12) if split else goal
		var reach:=u*u
		var prev:=origin
		for j in range(13):
			var t:=clampf(reach-(12-j)*.033,0.,1.)
			var pt:=origin.lerp(end,t)
			if kind==Kind.ARC:
				pt+=side*sin(PI*t)*sin(j*7.63+i*2.7+progress*36.)*27.
			elif kind==Kind.VOID:
				pt+=side*sin(t*TAU*1.6+i*2.)*sin(t*PI)*64.
			elif kind==Kind.WIND or kind==Kind.TRICK:
				pt+=side*sin(t*TAU)*(85.+i*12.)*(-1 if i%2 else 1)
			elif kind!=Kind.PRECISION:
				pt+=side*sin(PI*t)*(i-2)*30.
			if j and t>0:
				var width:=float(j)/12.*(16. if heavy else 10.)
				draw_line(prev,pt,INK,width+4.,true)
				if kind==Kind.WIND:draw_line(prev+side*17,pt+side*17,Color(hue,.8),width*.43,true)
				draw_line(prev,pt,hue,width,true)
				draw_line(prev,pt,Color("f5e9ce"),width*.33,true)
				if kind==Kind.FIRE and j%2==0:
					draw_circle(pt+side*sin(j*4.+i*8.)*14.,width*.44,hue,true,-1,true)
			prev=pt
		if u<=1.:
			match kind:
				Kind.GOLD:
					draw_circle(prev,17.,Color("19191d"),true,-1,true)
					draw_circle(prev,14.,hue,true,-1,true)
					draw_arc(prev,10.,0.,TAU,24,Color("fff6bf"),3.,true)
					draw_line(prev-Vector2(0,6),prev+Vector2(0,6),Color("ab5d19"),4.,true)
				Kind.TRICK:
					var d:=Vector2.from_angle(9.*u)*19.
					var b:=d.orthogonal()*.65
					var card:=PackedVector2Array([prev+d+b,prev-d+b,prev-d-b,prev+d-b,prev+d+b])
					draw_colored_polygon(card,hue)
					draw_polyline(card,INK,4.,true)
				Kind.PRECISION:
					var radius:=22.+(1.-u)*63.
					draw_arc(goal,radius,0.,TAU,48,hue,3.,true)
					for k in 4:
						var d:=Vector2.from_angle(k*PI/2.)
						draw_line(goal+d*(radius-10.),goal+d*(radius+12.),hue,4.,true)
				Kind.VOID:
					draw_circle(prev,21.,INK,true,-1,true)
					draw_arc(prev,16.,0.,TAU,28,hue,2.,true)
					draw_circle(prev,8.,hue,true,-1,true)
					draw_circle(prev,3.,INK,true,-1,true)
				_:draw_circle(prev,9. if heavy else 6.,hue,true,-1,true)
	if not allow_flash:return
	for i in (2 if split else 1):
		var t:float=(progress-.32-.11*i)/.49
		if t<=.002 or t>=1:continue
		var center:=goal+Vector2(26*(i*2-1),0) if split else goal
		var size:float=(132. if heavy else 84.)*sqrt(t)
		var col:=Color(hue,1.-t)
		var rays:=15 if heavy else 9
		var burst:=PackedVector2Array()
		for j in rays*2:
			var length:=size*(.56 if j%2 else 1.+.23*sin(j*6.92))
			burst.append(center+Vector2.from_angle(j*PI/rays+.2)*length)
		burst.append(burst[0])
		draw_colored_polygon(burst,Color(hue,.48*(1.-t)))
		draw_polyline(burst,Color(INK,1.-t),10.,true)
		draw_polyline(burst,col,5.,true)
		if kind==Kind.STEEL or broken:
			for n in 9:
				var d:=Vector2.from_angle(n*TAU/9.+.17)
				var p:=center+d*(25+size)+Vector2(0,39*t*t)
				draw_colored_polygon(PackedVector2Array([p+d*15,p-d*9+d.orthogonal()*7,p-d*7-d.orthogonal()*6]),col)
