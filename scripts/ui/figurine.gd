extends "res://scripts/ui/workshop.gd"
const Block=preload("res://scripts/ui/block.gd")
var eyes:Array[MeshInstance3D]=[]
var fists:Array[Node3D]=[]
var kind:=""
var neutral:=Transform3D.IDENTITY
var phase:=0.
var alive:=true
var hostile:=false
var recoil:=0.

# Rigid cardboard standee with two independently animated dice and action marks.
func build(id:String)->void:
	kind=id
	var player:=Sprite3D.new()
	player.texture=Block.person(id)
	player.pixel_size=3.45/player.texture.get_width()
	player.double_sided=true
	player.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR
	add_child(player)
	for i in 2:
		var side:=float(i*2-1)
		var hand:=Node3D.new()
		add_child(hand)
		fists.append(hand)
		box(Vector3.ZERO,Vector3.ONE*.49,BRASS if i else BONE,ROUND,Vector3.ZERO,hand)
		for j in [-1,0,1]:
			wheel(Vector3(j*.12,j*.12,.249),.085,.014,INK,FLAT,Vector3(PI/2,0,0),12,hand)
		var tick:=box(Vector3(side*1.52,1.08,.04),Vector3(.09,.213,.04),BRASS,LIT,Vector3(0,0,side*-.66))
		eyes.append(tick)
	animate(0.,false)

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
	var size:=Vector3.ONE*press*(1.-.93*fall*fall)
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
