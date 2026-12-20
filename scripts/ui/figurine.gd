extends "res://scripts/ui/workshop.gd"
# Small articulated table figures. Facing +Z, origin at the centre of the die.
const FRONT:=Vector3(PI/2.,0,0)
const PALETTES={
	"mage21":["2758a5","87f2ff"],"brute21":["b33721","ff7e2c"],
	"chemist21":["328b65","c1fd44"],"necro21":["763da9","49ffcc"],
	"winter17":["265799","83f3ff"],"oracle17":["722963","ff75aa"],
	"boss1":["a91f32",BRASS],"boss2":["2a557e",BLUE],"boss3":["217d68",BRASS],"boss4":["7244b2","d58dff"],
	"raven14":["533669",BRASS],"glass14":["3885b4",GEM],"hound14":["9b2829",RED],"shade14":["473267","a772ee"],
	"warden14":["234567",BRASS],"lynx14":["c3402b",BRASS],"moth14":["753e99","e596ff"],
	"guard":["345578",BLUE],"medic":["1b8468",GEM],"fuse":["932e28",RED],"elite":["96263e",RED]
}
var eyes:Array[MeshInstance3D]=[]
var fists:Array[Node3D]=[]
var crest:Node3D
var kind:=""
var neutral:=Transform3D.IDENTITY
var phase:=0.
var alive:=true
var hostile:=false
var recoil:=0.

# Each keeper has a different silhouette, visible even at table scale.
func clockmaker20(coat:String,edge:String)->void:
	wheel(Vector3(0,1.08,0),2.88,.17,DARK,FLAT,Vector3.ZERO,12)
	wheel(Vector3(0,1.2,0),2.11,.22,COPPER,METAL)
	piece("c12",Vector3(0,1.72,0),Vector3(2.,1.02,1.94),coat)
	wheel(Vector3(0,2.24,0),2.23,.16,BRASS,METAL,Vector3.ZERO,12)
	wheel(Vector3(0,1.37,0),2.05,.14,edge,LIT,Vector3.ZERO,12)
	for i in 12:
		var a:=i*PI/6.
		var dir:=Vector3(sin(a),cos(a),0)
		box(Vector3(0,1.82,1.)+dir*.56,Vector3(.17,.24,.14),COPPER,METAL,Vector3(0,0,-a))
	wheel(Vector3(0,1.82,1.05),1.10,.14,BRASS,METAL,FRONT)
	wheel(Vector3(0,1.82,1.14),.89,.09,DARK,FLAT,FRONT)
	wheel(Vector3(0,1.82,1.2),.67,.08,edge,LIT,FRONT)
	wheel(Vector3(0,1.82,1.26),.29,.08,BRASS,METAL,FRONT)
	for side in [-1,1]:
		var x:=float(side)
		wheel(Vector3(x*1.12,.28,0),1.18,.36,BRASS,METAL,Vector3(0,0,PI*.5),12)
		wheel(Vector3(x*1.32,.28,0),.78,.11,DARK,FLAT,Vector3(0,0,PI*.5),12)

func merchant20(coat:String,edge:String)->void:
	wheel(Vector3(0,1.12,0),2.73,.34,coat,FLAT,Vector3.ZERO,12)
	for j in 3:
		var h:=1.28+.21*j
		wheel(Vector3(.09*j,h,0),2.47-j*.18,.28,coat if j!=1 else GREEN,FLAT,Vector3(0,0,.08*(j-1)),12)
		wheel(Vector3(.09*j,h+.10,0),2.49-j*.18,.055,edge,METAL,Vector3(0,0,.08*(j-1)),12)
	for j in 3:
		var a:=.28+j*.27
		var pen:=Vector3(-.5,1.51,.66)+Vector3(-sin(a),cos(a),0)*.62
		box(pen,Vector3(.32,1.22-.14*j,.095),[LIGHT,GEM,BLUE][j],ROUND,Vector3(0,0,a))
		box(pen+Vector3.BACK*.06,Vector3(.042,1.03-.14*j,.04),DARK,FLAT,Vector3(0,0,a))
	box(Vector3(-.52,1.42,1.2),Vector3(.62,.62,.18),edge,METAL,Vector3(0,0,PI/4))
	box(Vector3(-.52,1.42,1.32),Vector3(.4,.4,.11),GEM,LIT,Vector3(0,0,PI/4))
	for j in 5:
		var tx:=(j-2.)*.43
		wheel(Vector3(tx,-.73+.16*absf(tx),1.22),.29,.08,BRASS,METAL,FRONT,10)

func mirror20(coat:String,edge:String)->void:
	for side in [-1,1]:
		var x:=float(side)
		for j in 3:
			var a:=-x*(.58+j*.42)
			var pos:=Vector3(x*(1.12+j*.12),.76-.43*j,-.58)
			piece("p4",pos,Vector3(.56,1.73,.62),edge if j==0 else coat,METAL,Vector3(0,.78,a))
			piece("p4",pos+Vector3.BACK*.12,Vector3(.21,1.37,.67),GEM if j==0 else edge,LIT,Vector3(0,.78,a))
	wheel(Vector3(0,1.06,0),2.32,.24,coat,FLAT,Vector3.ZERO,8)
	wheel(Vector3(0,1.21,0),2.38,.096,edge,METAL,Vector3.ZERO,8)
	for j in range(-2,3):
		var h:=1.54 if j==0 else (1.08 if abs(j)==2 else .68)
		var rot:=Vector3(0,.785,-.19*j)
		var pos:=Vector3(.51*j,1.13+h*.5,0)
		piece("p4",pos,Vector3(.89,h,.99),edge if j%2==0 else coat,METAL,rot)
		piece("p4",pos+Vector3.BACK*.15,Vector3(.32,h*.8,.92),GEM,LIT,rot)
	box(Vector3(0,1.27,1.13),Vector3(.63,.63,.17),DARK,ROUND,Vector3(0,0,.785))
	box(Vector3(0,1.27,1.24),Vector3(.43,.43,.09),edge,LIT,Vector3(0,0,.785))

func wizard21(coat:String,edge:String)->void:
	# A bent, two-piece hat with a four-sided ice clasp above the brim.
	wheel(Vector3(0,.82,0),3.12,.18,coat,FLAT,Vector3.ZERO,10)
	piece("p10",Vector3(.09,1.51,0),Vector3(2.42,1.56,2.25),coat,FLAT,Vector3(0,.24,-.24))
	piece("p6",Vector3(.62,2.11,0),Vector3(.81,1.27,.87),coat,FLAT,Vector3(0,0,-1.23))
	wheel(Vector3(0,.98,0),2.29,.17,BLUE,METAL,Vector3.ZERO,10)
	box(Vector3(0,1.04,1.56),Vector3(.52,.52,.25),"f3ffff",ROUND,Vector3(0,0,PI/4))
	box(Vector3(0,1.04,1.73),Vector3(.32,.32,.12),edge,LIT,Vector3(0,0,PI/4))
	for side in [-1,1]:
		piece("p4",Vector3(side*.92,.17,.91),Vector3(.48,1.41,.63),edge,METAL,Vector3(PI,.79,side*.11))
		piece("p4",Vector3(side*.54,-.58,1.04),Vector3(.97,.88,.68),"dcffff",FLAT,Vector3(PI,.79,side*.21))
	piece("p4",Vector3(0,-.8,1.21),Vector3(1.05,1.31,.68),edge,METAL,Vector3(PI,.79,0))

func berserker21(coat:String,edge:String)->void:
	const IRON="48516b"
	box(Vector3(0,1.06,0),Vector3(2.27,.75,2.08),IRON,ROUND)
	box(Vector3(0,.69,0),Vector3(2.38,.22,2.20),BRASS,METAL)
	box(Vector3(0,1.19,0),Vector3(.51,1.05,2.28),coat,ROUND)
	box(Vector3(0,.65,1.19),Vector3(.37,.37,.11),BRASS,METAL,Vector3(0,0,PI/4))
	for side in [-1,1]:
		var tilt:=Vector3(0,0,-side*1.14)
		wheel(Vector3(side*1.17,1.04,0),.82,.38,BRASS,METAL,tilt,8)
		wheel(Vector3(side*1.47,1.18,0),.64,.63,BONE,FLAT,tilt,8)
		piece("p8",Vector3(side*1.72,1.75,0),Vector3(.74,1.14,.74),BONE,FLAT,Vector3(0,0,side*.12))
		wheel(Vector3(side*.79,.69,1.11),.14,.08,LIGHT,METAL,FRONT,8)
		box(Vector3(side*.78,-.31,.95),Vector3(.59,.82,.4),coat,ROUND,Vector3(0,0,-side*.19))
		piece("p5",Vector3(side*.52,-.4,1.22),Vector3(.23,.48,.28),BONE,FLAT,Vector3(0,0,side*.21))
	piece("p5",Vector3(0,-.88,1.15),Vector3(1.94,1.15,.88),coat,FLAT,Vector3(PI,0,0))
	piece("p5",Vector3(0,-.86,1.29),Vector3(1.03,.86,.92),edge,FLAT,Vector3(PI,0,0))

func alchemist21(coat:String,edge:String)->void:
	box(Vector3(0,.96,0),Vector3(2.09,.84,2.12),coat,ROUND,Vector3(0,0,.07))
	box(Vector3(0,.24,0),Vector3(2.17,.54,1.98),DARK,ROUND)
	box(Vector3(0,-.59,1.04),Vector3(.93,.88,.42),DARK,ROUND,Vector3(0,0,PI/4))
	box(Vector3(0,-.51,1.28),Vector3(.32,.64,.26),BRASS,METAL)
	box(Vector3(0,-.52,1.43),Vector3(.09,.43,.06),INK)
	for side in [-1,1]:
		var tube:=Vector3(side*1.12,.67,-.4)
		var tilt:=Vector3(0,0,-side*.32)
		wheel(tube,.46,1.54,DARK,FLAT,tilt,8)
		wheel(tube+Vector3(side*.09,.26,0),.48,.61,edge,LIT,tilt,8)
		var pos:=Vector3(side*.49,.22,1.04)
		wheel(pos,1.04,.23,BRASS,METAL,FRONT,12)
		wheel(pos+Vector3.BACK*.13,.87,.17,INK,FLAT,FRONT,12)
		wheel(pos+Vector3.BACK*.2,.71,.12,edge,LIT,FRONT,12)
		box(pos+Vector3(-.12,.1,.28),Vector3(.095,.38,.04),"ffffff",LIT,Vector3(0,0,-.65))
		wheel(Vector3(side*.65,-.6,1.13),.66,.35,DARK,FLAT,FRONT,10)
		wheel(Vector3(side*.65,-.6,1.34),.4,.15,edge,LIT,FRONT,10)

func summoner21(coat:String,edge:String)->void:
	box(Vector3(0,.13,-.09),Vector3(2.46,2.36,2.15),coat,ROUND)
	piece("p4",Vector3(0,1.53,0),Vector3(3.43,1.52,3.31),coat,FLAT,Vector3(0,.79,0))
	box(Vector3(0,.11,.68),Vector3(1.84,1.57,.96),BONE,ROUND)
	box(Vector3(0,-.31,1.19),Vector3(.3,.3,.11),DARK,FLAT,Vector3(0,0,.785))
	for side in [-1,1]:
		box(Vector3(side*.42,.23,1.17),Vector3(.7,.61,.12),INK,ROUND,Vector3(0,0,side*.41))
		box(Vector3(side*1.04,.14,1.04),Vector3(.47,2.,.38),coat,ROUND,Vector3(0,0,side*.19))
		box(Vector3(side*.51,1.1,1.03),Vector3(1.48,.54,.42),coat,ROUND,Vector3(0,0,-side*.49))
		piece("p4",Vector3(side*1.32,1.19,.48),Vector3(.76,1.40,.68),edge,LIT,Vector3(0,.78,-side*.34))
	for n in range(-1,2):
		box(Vector3(.29*n,-.64,1.15),Vector3(.24,.42,.18),BONE,ROUND)
	box(Vector3(0,1.3,1.21),Vector3(.6,.6,.16),BRASS,METAL,Vector3(0,0,PI/4))
	box(Vector3(0,1.3,1.34),Vector3(.36,.36,.15),edge,LIT,Vector3(0,0,PI/4))

# Only the animated props live outside the static MultiMeshes.
func equip21(fist:Node3D,edge:String)->void:
	match kind:
		"brute21":
			wheel(Vector3(0,.4,0),.16,2.05,OAK,WOOD,Vector3.ZERO,8,fist)
			box(Vector3(.04,1.16,0),Vector3(.52,.49,.39),BRASS,METAL,Vector3.ZERO,fist)
			box(Vector3(.39,1.14,0),Vector3(.65,.84,.35),"526783",ROUND,Vector3(0,0,.11),fist)
			box(Vector3(.74,1.18,0),Vector3(.19,1.02,.29),"e0ffff",METAL,Vector3(0,0,.11),fist)
		"chemist21":
			jewel(Vector3(0,.62,0),.8,edge,LIT,fist)
			jewel(Vector3(-.09,.74,.34),.18,"faffed",LIT,fist)
			wheel(Vector3(0,1.02,0),.36,.36,edge,METAL,Vector3.ZERO,8,fist)
			wheel(Vector3(0,1.23,0),.46,.17,COPPER,WOOD,Vector3.ZERO,8,fist)
		"necro21":
			wheel(Vector3(0,.53,0),.13,2.24,BONE,FLAT,Vector3.ZERO,8,fist)
			for side in [-1,1]:
				piece("p4",Vector3(side*.23,1.57,0),Vector3(.28,.92,.35),BONE,FLAT,Vector3(0,0,-side*.52),fist)
			jewel(Vector3(0,1.91,0),.48,edge,LIT,fist)

func build(id:String)->void:
	kind=id
	var colors:Array=PALETTES.get(id,["186061",GEM])
	var coat:String=colors[0]
	var edge:String=colors[1]
	var royal:=id.begins_with("boss") or id in ["raven14","glass14","hound14","shade14","oracle17","winter17"]
	batching=true
	# Segmented cape and folded collar.
	for k in range(-3,4):
		var angle:=k*.33
		box(Vector3(1.02*sin(angle),-.7,-.85*cos(angle)),Vector3(.57,1.42,.19),coat,0,Vector3(.35*cos(angle),-angle,.34*sin(angle)))
	box(Vector3(0,-.8,0),Vector3(2.27,.53,2.18),coat,ROUND)
	box(Vector3(0,-.96,0),Vector3(2.15,.16,2.09),DARK,ROUND)
	if id not in ["necro21","chemist21","brute21","mage21"]:
		box(Vector3(0,-.77,1.14),Vector3(.42,.42,.13),BRASS,METAL,Vector3(0,0,PI/4))
		box(Vector3(0,-.77,1.23),Vector3(.25,.25,.07),edge,LIT,Vector3(0,0,PI/4))
	var face:String={"shade14":"aaa7df","mage21":"203855","chemist21":"37795e"}.get(id,"fff0c8")
	box(Vector3(0,.15,0),Vector3(1.98,1.85,1.9),face,ROUND)
	for side in [-1,1]:
		var x:float=side
		for i in 3:
			wheel(Vector3(x*.994,.15+(i-1)*.43,(1-i)*.42),.235,.028,DARK,FLAT,Vector3(0,0,PI/2),16)
		if id in ["chemist21","necro21"]:continue
		# Independent eyelids. A dark bevel stays visible around each eye.
		var eye_angle:=Vector3(0,0,x*.30)
		box(Vector3(x*.44,.2,.96),Vector3(.63,.39,.11),INK,ROUND,eye_angle)
		box(Vector3(x*.44,.385,1.03),Vector3(.77,.15,.13),DARK,ROUND,eye_angle)
		wheel(Vector3(x*.4,-.17,.958),.095,.035,coat,FLAT,FRONT,10)
		box(Vector3(x*.13,-.30,.966),Vector3(.33,.077,.055),DARK,ROUND,Vector3(0,0,-x*.42))
		if id in ["lynx14","hound14","elite"]:
			piece("p4",Vector3(.8*x,1.19,0),Vector3(.88,.96,1.04),coat,0,Vector3(0,.79,-x*.22))
			piece("p4",Vector3(.215*x,-.39,1.),Vector3(.19,.29,.12),BONE,0,Vector3(PI,0,0))
		if id in ["moth14","raven14"]:
			for f in 3:
				box(Vector3(x*(1.15+.12*f),.93-f*.49,-.41),Vector3(.49,1.44,.27),coat if f!=1 else edge,ROUND,Vector3(0,0,-x*.83))
	if id=="mage21":wizard21(coat,edge)
	elif id=="brute21":berserker21(coat,edge)
	elif id=="chemist21":alchemist21(coat,edge)
	elif id=="necro21":summoner21(coat,edge)
	elif id=="winter17":
		for sign_x in [-1,1]:
			for i in 3:
				piece("p4",Vector3(sign_x*(1.3+i*.2),.55-i*.45,-.54),Vector3(.58,1.81,.5),edge if i%2==0 else BLUE,METAL,Vector3(.1,.77,-sign_x*(.49+i*.28)))
		for i in 5:
			piece("p4",Vector3((i-2)*.44,1.46,0),Vector3(.86,2.1-.43*(i%2),1.2),edge if i%2==0 else BONE,METAL,Vector3(0,.66,(2-i)*.3))
		box(Vector3(0,1.02,0),Vector3(2.28,.27,2.11),BRASS,METAL)
		box(Vector3(0,1.06,1.12),Vector3(.58,.58,.12),edge,LIT,Vector3(0,0,PI/4))
	elif id=="oracle17":
		for side in [-1,1]:
			box(Vector3(side*1.06,.08,0),Vector3(.52,2.08,2.29),coat,ROUND,Vector3(.0,.0,side*.18))
			piece("p4",Vector3(side*1.2,1.48,0),Vector3(.91,1.99,.96),BRASS,METAL,Vector3(.1,.78,-side*.41))
		box(Vector3(0,1.1,0),Vector3(2.51,.68,2.25),coat,ROUND)
		box(Vector3(0,1.19,1.19),Vector3(1.09,1.09,.18),BRASS,METAL,Vector3(0,0,.785))
		wheel(Vector3(0,1.18,1.31),.83,.18,edge,LIT,FRONT)
		wheel(Vector3(0,1.18,1.42),.34,.12,INK,FLAT,FRONT)
	elif id=="boss2":clockmaker20(coat,edge)
	elif id=="boss3":merchant20(coat,edge)
	elif id=="boss4":mirror20(coat,edge)
	elif royal:
		wheel(Vector3(0,1.01,0),2.25,.25,COPPER,METAL)
		wheel(Vector3(0,1.17,0),2.28,.22,BRASS,METAL)
		wheel(Vector3(0,1.32,0),2.33,.092,LIGHT,METAL)
		wheel(Vector3(0,1.32,0),1.81,.16,coat)
		for j in 8:
			var a:=j*PI/4.
			var h:=.98 if j%2==0 else .58
			var pt:=Vector3(sin(a)*1.03,1.28,cos(a)*1.03)
			piece("p4",pt+Vector3.UP*h*.5,Vector3(1.09,h,.57),BRASS,METAL,Vector3(0,a,0))
			jewel(pt+Vector3.UP*h,.20,edge if j%2 else LIGHT,METAL)
		box(Vector3(0,1.34,1.18),Vector3(.39,.39,.13),COPPER,METAL,Vector3(0,0,PI/4))
		box(Vector3(0,1.34,1.26),Vector3(.27,.27,.11),GEM if id=="boss1" else edge,LIT,Vector3(0,0,PI/4))
	elif id in ["guard","warden14","elite"]:
		box(Vector3(0,.94,0),Vector3(2.32,.56,2.20),coat,ROUND)
		box(Vector3(0,.71,0),Vector3(2.36,.16,2.24),BRASS,METAL)
		box(Vector3(0,.52,1.05),Vector3(.21,.76,.17),edge,METAL)
		box(Vector3(0,1.45,-.08),Vector3(.42,.74,1.42),RED,ROUND,Vector3(.28,0,0))
	elif id=="medic":
		box(Vector3(0,1.02,0),Vector3(2.1,.67,2.1),BONE,ROUND)
		for a in [0.,PI/2.]:box(Vector3(0,1.04,1.08),Vector3(.19,.57,.07),RED,0,Vector3(0,0,a))
	elif id=="fuse":
		wheel(Vector3(0,1.12,0),.82,.38,DARK)
		box(Vector3(.17,1.54,0),Vector3(.19,.8,.18),COPPER,0,Vector3(0,0,-.61))
		jewel(Vector3(.4,1.86,0),.47,"ff8531",LIT)
	elif id!="lynx14":
		box(Vector3(0,1.,0),Vector3(2.21,.56,2.12),coat,ROUND,Vector3(.08,0,-.09))
		box(Vector3(0,-.47,.94),Vector3(2.14,.47,.36),coat,ROUND,Vector3(.06,0,.1))
		for sgn in [-1,1]:
			box(Vector3(sgn*1.04,.21,-.08),Vector3(.3,1.35,1.95),coat,ROUND)
	if id=="raven14":piece("p4",Vector3(0,-.18,1.29),Vector3(.76,.92,.78),BRASS,METAL,Vector3(1.98,.5,0))
	if id in ["boss2","boss3","boss4","glass14","shade14"]:
		wheel(Vector3(.53,.04,1.08),.94,.1,COPPER,METAL,FRONT)
		wheel(Vector3(.53,.04,1.16),.83,.11,LIGHT,METAL,FRONT)
		wheel(Vector3(.53,.04,1.24),.68,.105,BONE if id=="boss2" else edge,FLAT,FRONT,8)
		if id=="boss2":
			box(Vector3(.53,.19,1.32),Vector3(.05,.32,.05),INK)
			box(Vector3(.62,-.04,1.32),Vector3(.27,.05,.05),INK,0,Vector3(0,0,-.68))
		else:box(Vector3(.53,.04,1.32),Vector3(.09,.49,.05),BONE,LIT,Vector3(0,0,-.66))
	bake()
	for side in [-1,1]:
		var x:float=side
		var eye:=box(Vector3(x*.396,.185,1.025),Vector3(.276,.213,.066),("ff642d" if royal and id not in ["winter17","oracle17"] else edge),LIT,Vector3(0,0,x*.3))
		if id=="necro21":eye.position.z=1.27
		if id=="chemist21":
			eye.position=Vector3(x*.49,.20,1.36)
			eye.material_override=mat(INK,FLAT)
		eyes.append(eye)
		var fist:=Node3D.new()
		add_child(fist)
		fists.append(fist)
		wheel(Vector3(0,-.23,0),.71,.23,BRASS,METAL,Vector3.ZERO,10,fist)
		box(Vector3.ZERO,Vector3(.69,.58,.64),coat,ROUND,Vector3.ZERO,fist)
		for j in 3:
			box(Vector3(.212*(j-1),.115,.265),Vector3(.193,.38,.32),BONE,ROUND,Vector3(.27,0,0),fist)
		box(Vector3(-x*.28,-.04,.27),Vector3(.24,.25,.39),BONE,ROUND,Vector3.ZERO,fist)
		if x>0:equip21(fist,edge)
		if x>0 and royal:
			crest=fist
			wheel(Vector3(.03,.54,0),.087,2.37,BRASS,METAL,Vector3.ZERO,8,fist)
			for k in 2:
				piece("p4",Vector3(.03,1.8+k*.39,0),Vector3(.6,.44,.6),edge,METAL,Vector3(k*PI+PI,0,0),fist)
			jewel(Vector3(.03,2,0),.32,LIGHT,LIT,fist)
	animate(0.,false)

# All poses use the same normalized clock as the projectiles and HP meters.
# Rebuild from the rest pose each frame. Skipping never leaves a rotated fist.
func perform20(base:Transform3D,beat:float,impact_at:float,action:String,heavy:bool,defeated:bool,blocked:bool,second:bool)->void:
	var time:=maxf(0.,beat-impact_at)
	var struck:=impact_at<1.
	var prep:=sin(PI*smoothstep(.02,impact_at,beat)) if struck else 0.
	var flinch:=sin(PI*smoothstep(0.,.32,time)) if struck else 0.
	var attack:=sin(PI*smoothstep(.48,.965,beat)) if not defeated else 0.
	var brace:=smoothstep(.05,.28,beat)*(1.-smoothstep(.43,.64,beat)) if blocked else 0.
	var fall:=smoothstep(.04,1.-impact_at,time) if defeated else 0.
	var weight:=(1.34 if heavy else .92)*(.32 if blocked else 1.)
	var swing:=flinch*weight
	var sign_x:=-1. if kind in ["guard","boss2","oracle17","glass14","fuse"] else 1.
	var offset:=Vector3(.32*sign_x*swing,.22*prep+.52*swing,-.67*swing)
	var rot:=Vector3(.12*prep-.43*swing,-.19*prep*sign_x,.32*swing*sign_x)
	recoil=(1.-beat) if struck and beat>=impact_at else 0.
	var press:=1.-.085*prep+.052*swing
	for i in 2:
		var side:=float(i*2-1)
		var fist:=fists[i]
		var ready:=brace if blocked else .32*prep
		fist.position=Vector3(side*(1.38-.81*ready+.35*swing),-.46+.22*prep+.61*ready-.44*swing,.76+.84*ready)
		fist.rotation=Vector3(-.2-.75*ready,.23*side,side*(-.14+.62*ready+.38*swing))
		eyes[i].scale.y=.213*maxf(.14,1.-flinch*.83-fall)
	if defeated:
		# The guard topples under its weight. Agile figures tumble outwards.
		var rigid:=kind in ["guard","warden14","boss1","winter17","brute21"]
		offset.y+=sin(PI*fall)*(.65 if rigid else 1.18)-fall*1.52
		offset.x+=sign_x*fall*.8
		rot.x-=fall*(1.72 if rigid else .5)
		rot.y+=fall*(.38 if rigid else 4.80)
		rot.z-=sign_x*fall*1.4
		for i in 2:
			fists[i].position+=Vector3((i*2-1)*fall,1.52*fall,0)
			fists[i].rotation.z+=(i*2-1)*1.5*fall
	elif action:
		var hand:=fists[1]
		var lead:=sin(PI*smoothstep(.41,.70,beat))
		var thrust:=sin(PI*smoothstep(.58,.98,beat))
		rot.y+=.31*lead-.46*thrust
		offset.y+=.24*lead
		match action:
			"freeze21":
				# Draw the frost in, then send it out with both palms.
				for i in 2:
					var side:=float(i*2-1)
					fists[i].position+=Vector3(-side*.65,.31,.89)*lead+Vector3(side*.31,.81,1.19)*thrust
					fists[i].rotation.x-=1.07*thrust
					fists[i].rotation.z+=side*.94*attack
				offset.y+=.38*attack
				rot.x+=.22*thrust
			"rage21":
				hand.position+=Vector3(-.14,1.15,.42)*lead+Vector3(.32,-.08,1.04)*thrust
				hand.rotation.x+=.68*lead-1.11*thrust
				fists[0].position+=Vector3(.47,.35,.68)*attack
				offset.y-=.53*thrust
				rot.z+=.28*lead-.37*thrust
				rot.x+=.32*thrust
			"poison21":
				# Tip the flask wide of the mask.
				hand.position+=Vector3(.27,1.12,.54)*attack
				hand.rotation.z+=.22*lead-1.84*thrust
				fists[0].position.z+=.83*thrust
				rot.z-=.23*thrust
			"revive21":
				hand.position+=Vector3(.09,.54,.11)*attack
				hand.rotation.z-=.57*thrust
				fists[0].position+=Vector3(-.14,1.1,.38)*attack
				fists[0].rotation.x-=1.32*attack
				offset.y+=.36*attack
				rot.x-=.21*attack
			"interrupt21":
				# A broken wind-up and an unsteady retreat.
				var rattle:=sin(beat*47.)*thrust
				for i in 2:
					var side:=float(i*2-1)
					fists[i].position+=Vector3(side*.36,.56,.14)*lead+Vector3(-side*.19,-.37,.11)*thrust
					fists[i].rotation.z-=side*.64*thrust
					eyes[i].scale.y*=1.-.86*attack
				rot.y+=.46*thrust+.23*rattle
				rot.z+=.11*rattle
				rot.x+=.42*thrust
				offset.y-=.44*thrust
				press-=.15*thrust
			"heal":
				hand.position+=Vector3(.36,1.36,.74)*attack
				hand.rotation.z-=1.12*attack
				rot.z-=.32*attack
			"take":
				fists[0].position+=Vector3(.5,.3,1.28)*lead+Vector3(1.13,.91,.26)*thrust
				fists[0].rotation.x-=1.24*lead
				offset.x-=.4*lead
				rot.z+=.24*thrust
			"guard","fuse":
				for i in 2:
					fists[i].position+=Vector3(-float(i*2-1)*.92,.92,1.05)*attack
					fists[i].rotation.z+=float(i*2-1)*.74*attack
				rot.x-=.28*attack
				offset.y-=.35*thrust
			_:
				# The clockmaker sweeps the staff. The king strikes down.
				if kind in ["boss2","glass14","moth14"]:
					hand.position+=Vector3(-1.28*thrust,.9*lead,thrust)
					hand.rotation.z+=1.46*thrust-.58*lead
					rot.z-=.33*thrust
				elif kind in ["boss4","oracle17","shade14"]:
					for i in 2:
						fists[i].position+=Vector3(float(i*2-1)*.32,.93,1.12)*attack
						fists[i].rotation.x-=.67*attack
					offset.y+=.48*attack
					rot.y-=.31*thrust
				else:
					hand.position+=Vector3(-.6*thrust,1.02*lead-.36*thrust,1.1*thrust)
					hand.rotation.x-=1.35*thrust-.51*lead
					rot.x+=.34*thrust
					offset.y-=.42*thrust
				offset.z+=.72*thrust
	if second and not defeated:
		offset.y+=.25*attack
		rot.x-=.24*attack
	var size:=Vector3(1./sqrt(press),press,1./sqrt(press))*(1.-.93*fall*fall)
	transform=base*Transform3D(Basis.from_euler(rot)*Basis.from_scale(size),offset)

func animate(dt:float,moving:bool)->void:
	if moving:phase+=dt
	var t:=phase if moving else .0
	var blink:=.06+.94*smoothstep(0.,.10,absf(fmod(t+1.,3.3)-1.9))
	var pace:=.65 if kind=="guard" else (1.33 if kind in ["fight","lynx14","fuse"] else 1.)
	t*=pace
	for i in eyes.size():
		eyes[i].scale.y=.213*blink
		var side:=float(i*2-1)
		fists[i].position=Vector3(side*1.38,-.48+.12*sin(2.8*t+2.*i),.73+.16*cos(t*2.7+i))
		fists[i].rotation=Vector3(-.2,.23*side,side*(-.14+.09*sin(t*2.1+i)))
	var turn:=Vector3(.026*sin(t*1.7),.12*sin(t*.97),.051*sin(1.62*t))
	var shift:=Vector3(0,.074*sin(t*2.4),0)
	match kind:
		"mage21":
			shift.y+=.13*sin(t*2.4)
			for i in 2:
				fists[i].position.y+=.33+.13*sin(t*2.4+PI*i)
				fists[i].rotation.z+=float(i*2-1)*.52
		"brute21":
			var pant:=sin(t*4.6)
			shift.y+=.058*pant
			turn.x+=.12+.05*pant
			fists[0].position+=Vector3(.34,.32,.45)
			fists[1].rotation.z-=.18+.14*pant
		"chemist21":
			var swirl:=sin(t*2.93)
			fists[1].position.y+=.46+.21*swirl
			fists[1].rotation.z+=.1+.26*swirl
			turn.z-=.09*swirl
		"necro21":
			shift.y+=.12*sin(1.75*t)
			fists[0].position.y+=.48+.21*cos(t*1.73)
			fists[1].rotation.z-=.28+.09*sin(t*1.73)
	if kind in ["oracle17","moth14","boss4"]:shift.y+=.14*sin(t*2.1)
	if kind=="guard":
		fists[0].position+=Vector3(.4,.42,.41)
		fists[0].rotation.z-=.45
	if kind=="boss2":turn.z=.059*roundf(sin(t*2.)*2.)
	if kind in ["boss3","fight"]:fists[0].rotation.x+=.18*sin(t*4.2)
	transform=neutral*Transform3D(Basis.from_euler(turn),shift)
