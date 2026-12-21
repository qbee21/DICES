extends Node2D

# Read-only choreography. Derive the action and each actor's pose from the
# already committed attack, including spillover and healing on the same turn.
const Finish=preload("res://scripts/ui/finish21.gd")
const Stage=preload("res://scripts/ui/stage20.gd")
const P=preload("res://scripts/core/numbers.gd")
const C=preload("res://scripts/core/combat.gd")
const ICE=Color("82ebff")
const GOLD=Color("ffcd68")
const HEAL=Color("6af8a8")
const ROSE=Color("ff6996")
const VENOM=Color("cbff6a")
const VIOLET=Color("db9aff")
const DARK=Color("071d26")
var actors:Array[Dictionary]=[]
var portraits:Array
var bars:Array
var hp_after:Array
var stage:Stage
var beat:=0.
var heavy:bool
var full:bool
var moon:=false
var particles:bool
var flash:bool
var retaliate_only:bool
var shielded:bool
var pierce:bool
var picked:int
var ink:Node2D
var banner:Control
var tint:=GOLD
var text_color:=GOLD
var reply:Dictionary
var art:String
var on_contact:Callable
var touched:=false
var break_kind:=-1
var slow_finish:=false
var excess:=false

func plan(old:Dictionary,hit:Dictionary,kind:String,large:bool,closeup:bool)->void:
	heavy=large
	full=closeup
	reply=hit
	art=kind
	picked=old.pick
	hp_after=hit.hp
	retaliate_only=hit.hand<0
	shielded=old.block>0. and not retaliate_only
	pierce=hit.pierce
	var team:bool=old.hp.size()==2
	excess=Finish.overkill(old,hit)
	slow_finish=full and Finish.dramatic(kind,old,hit)
	for i in old.hp.size():
		var ally:bool=i==0 and team
		var revived:bool=hit.get("revived21",-1)==i
		var restore:float=hit.hp[i] if revived else (hit.heal if i==1 else 0.)
		var low:=C.minus(hit.hp[i],restore)
		var dealt:=C.minus(old.hp[i],low)
		var dead:bool=old.hp[i]>0. and hit.hp[i]<=0.
		if dead and (i==picked or break_kind<0):break_kind=Finish.break_kind(kind,i,team)
		var phase:bool=hit.second and not old.second
		var action:=""
		var col:=GOLD
		if hit.hp[i]>0.:
			if hit.effect:
				action=hit.effect
				col=ICE if action=="ice17" else (VENOM if action=="poison21" else ROSE)
			elif ally and hit.heal:
				action="heal"
				col=HEAL
			elif ally and kind=="sappers" and old.turn%2 and hit.block:
				action="fuse"
				col=GOLD
			elif hit.tax and i==0:
				action="take"
			elif hit.block and not ally:
				action="guard" if team or kind not in ["boss1","boss2","boss3","boss4"] else "ward"
				col=VIOLET if hit.echo else ICE
			elif phase:action="phase"
		var pos:=Vector2(552.+446*i,254.)
		var dest:=Vector2(650.+350*i,578.) if team else Vector2(782,589)
		var at:=.32 if i==picked else (.48 if dealt>0. else 2.)
		if retaliate_only:at=2.
		var blocked:bool=i==picked and shielded and not pierce and hit.damage<=0.
		actors.append({"origin":pos,"dest":dest if full else pos,"size":61. if team else 69.,
			"time":at,"alive":old.hp[i]>0. or revived,"dead":dead,"revived":revived,"absent":old.hp[i]<=0.,"phase":phase,"blocked":blocked,
			"action":action,"color":col,"low":low,"restore":restore,"dealt":dealt})
		if action:text_color=col
	if hit.heal:text_color=HEAL
	elif hit.effect:text_color=ICE if hit.effect=="ice17" else (VENOM if hit.effect=="poison21" else ROSE)
	elif hit.tax:text_color=GOLD

func begin(sec:float,lead:float=0.)->void:
	ink=Node2D.new()
	add_child(ink)
	ink.z_index=10
	ink.draw.connect(foreground)
	sample(0.)
	var clock:=create_tween()
	if lead>0:clock.tween_interval(lead)
	clock.tween_method(sample,0.,1.,sec)

func zoom_for(a:Dictionary)->float:
	if not full:return 0.
	return smoothstep(.0,.30,beat)*(1.-smoothstep(.82,1.,beat) if not a.dead else 1.)

func location(a:Dictionary)->Vector2:
	return a.origin.lerp(a.dest,zoom_for(a))

func sample(v:float)->void:
	beat=Finish.clock(v) if slow_finish and particles else v
	if beat>=.32 and not touched:
		touched=true
		if on_contact.is_valid():on_contact.call()
	for i in actors.size():
		var a:=actors[i]
		if not a.alive:continue
		var point:=location(a)
		var z:=zoom_for(a)
		if stage:
			stage.pose(i,point,z,beat,a,heavy,particles and full,excess)
		else:
			var img:TextureRect=portraits[i]
			var recoil:=sin(PI*smoothstep(0.,.32,beat-a.time))
			var counter:=sin(PI*smoothstep(.44,.95,beat)) if a.action else 0.
			var fall:=smoothstep(.07,1.-a.time,beat-a.time) if a.dead else 0.
			img.z_index=18
			img.position=point-img.size*.5+Vector2(27.*recoil-17.*counter,54.*fall-26.*counter)
			img.rotation=.25*recoil-.24*counter+fall*2.7
			img.scale=Vector2.ONE*(1.+z*(.68 if actors.size()==2 else .98))*(1.-fall*.78)
			img.modulate.a=1.-fall
			if a.revived:
				var factor:=Finish.rise(beat,a.absent)
				img.scale*=factor
				img.modulate.a=factor
			elif a.dead and particles and full:
				img.modulate.a*=1.-smoothstep(.075,.19,beat-a.time)
		meter(i,a)
	if banner:
		banner.modulate.a=smoothstep(.34,.55,v)
		banner.position.y=665.-14.*smoothstep(.34,.57,v)
	queue_redraw()
	ink.queue_redraw()

func meter(i:int,a:Dictionary)->void:
	if beat<a.time and not (a.restore and beat>=.65):return
	var row:Array=bars[i]
	var reading:Label=row[0]
	var bar:Panel=row[1]
	var limit:float=row[2]
	var hp:float=hp_after[i] if beat>=.67 or not a.restore else a.low
	var final:=P.fmt(hp)+"  /  "+P.fmt(limit)
	if reading.text!=final:
		reading.text=final
		var width:=reading.get_theme_font("font").get_string_size(final,HORIZONTAL_ALIGNMENT_LEFT,-1,24).x
		reading.add_theme_font_size_override("font_size",clampi(int(252.*24./maxf(1.,width)),12,24))
	var end:=clampf(pow(10.,P.exponent(a.low)-P.exponent(limit)),0.,1.) if a.low else 0.
	var start:float=row[3]
	var ratio:=lerpf(start,end,smoothstep(a.time,a.time+.23,beat))
	if a.restore:
		var healed:=clampf(pow(10.,P.exponent(hp_after[i])-P.exponent(limit)),0.,1.)
		ratio=lerpf(ratio,healed,smoothstep(.66,.93,beat))
	bar.size.x=ratio*261.
	bar.visible=ratio>.00001
	if row[4]:row[4].hide()
	if a.restore and beat>=.67:bar.self_modulate=HEAL

func _draw()->void:
	if not full:return
	var opacity:=smoothstep(0.,.23,beat)*(1.-smoothstep(.86,1.,beat))
	draw_rect(Rect2(215,370,1476,436) if moon else Rect2(473,394,1388,397),Color(Color('160d2b') if moon else DARK,.63*opacity))
	for a in actors:
		if not a.alive:continue
		var center:=location(a)
		var z:=zoom_for(a)
		var fade:=opacity*(1.-smoothstep(.52,.9,beat) if a.dead else 1.)
		var radius:=lerpf(58.,144. if actors.size()==2 else 167.,z)
		var col:Color=a.color if a.action else tint
		draw_circle(center,radius,Color(DARK,.78*fade),true,-1.,true)
		draw_arc(center,radius-3.,0.,TAU,80,Color(col,.64*fade),3.,true)
		draw_arc(center,radius-12.,0.,TAU,80,Color(col,.22*fade),2.,true)
		if not particles:continue
		for j in 24:
			var dir:=Vector2.from_angle(j*PI/12.+beat*.51)
			draw_line(center+dir*(radius-13.),center+dir*(radius+(5. if j%3==0 else -6.)),Color(col,.72*fade),3.,true)
		if a.dead:
			Finish.emblem(self,center,(beat-a.time)/(1.-a.time),art,excess)
		elif reply.effect:
			crest(center,radius,col,fade)
		elif a.phase:
			for j in 12:
				var dir:=Vector2.from_angle(j*PI/6.-beat*1.1)
				draw_line(center+dir*(radius*.68),center+dir*radius,Color(col,.65*fade),7.,true)

# Silhouettes around the second-phase attack keep the two curses distinct
# even when red and blue are difficult to tell apart.
func crest(center:Vector2,radius:float,col:Color,alpha:float)->void:
	var v:=smoothstep(.38,.70,beat)
	var strength:=alpha*v*(1.-smoothstep(.77,.96,beat))
	if strength<.025:return
	var hue:=Color(col,strength)
	var edge:=Color(col,.44*strength)
	var cold:bool=reply.effect=="ice17"
	var r:=radius*(.75+.28*v)
	var spokes:=6 if cold else 8
	draw_arc(center,r,0.,TAU,64,edge,5.,true)
	for k in spokes:
		var theta:=k*TAU/spokes+(v*.34 if cold else -v*.48)
		var d:=Vector2.from_angle(theta)
		var p:=center+d*r
		var axis:=d.orthogonal()
		if cold:
			draw_line(p-d*43.,p+d*25.,hue,5.,true)
			for side in [-1,1]:
				draw_line(p-d*14.,p+axis*side*20.+d*7.,hue,4.,true)
		elif reply.effect=="poison21":
			draw_arc(p,10.+6.*(k%2),0.,TAU,24,hue,4.,true)
			draw_circle(p-Vector2(3,3),3.,hue)
		else:
			draw_colored_polygon(PackedVector2Array([p+d*26.,p+axis*14.,p-d*21.,p-axis*14.]),hue)
			draw_circle(p,7.,DARK)
			draw_circle(p,3.,hue)
			draw_line(p,center+Vector2.from_angle(theta+TAU*3./spokes)*r,edge,3.,true)

func barrier(center:Vector2,radius:float,col:Color,alpha:float,crack:float)->void:
	if radius<2. or alpha<.01:return
	var verts:=PackedVector2Array()
	for i in 6:verts.append(center+Vector2.from_angle(i*PI/3.+PI*.5)*radius)
	ink.draw_colored_polygon(verts,Color(col,.16*alpha))
	for i in 6:
		var p:=verts[i]
		var q:=verts[(i+1)%6]
		var drift:=(p.lerp(q,.5)-center)*crack
		ink.draw_line(p+drift,q+drift,Color(col,alpha),6.,true)
		ink.draw_line(center.lerp(p,.83)+drift,center.lerp(q,.83)+drift,Color(col,alpha*.65),2.,true)
		if crack>0.:
			ink.draw_line(p+drift,p.lerp(center,.26)+drift,Color(col,alpha),3.,true)

func trail(a:Vector2,b:Vector2,u:float,col:Color,healing:bool)->void:
	for j in 10:
		var v:=clampf(u-.029*j,0.,1.)
		var pt:=a.lerp(b,v)-Vector2(0,120.*sin(PI*v))
		var amount:=1.-j*.09
		ink.draw_circle(pt,amount*12.,Color(col,.7*amount),true,-1.,true)
		if not j:
			if healing:
				for axis in [Vector2.RIGHT,Vector2.UP]:
					ink.draw_line(pt-axis*16.,pt+axis*16.,Color.WHITE,7.,true)
			else:ink.draw_circle(pt,7.,Color.WHITE)

func foreground()->void:
	if not particles:return
	var f:=1.-smoothstep(.87,1.,beat)
	var main:=location(actors[picked])
	if shielded and beat<.64:
		var crack:=smoothstep(.34,.64,beat) if not actors[picked].blocked and not pierce else 0.
		barrier(main,94. if full else 58.,GOLD if pierce else ICE,smoothstep(.05,.24,beat)*(1.-smoothstep(.41,.64,beat)),crack)
	if actors.size()==2:
		var other:=actors[1-picked]
		if other.dealt and beat>.32 and beat<.58:
			trail(main,location(other),smoothstep(.32,.49,beat),tint,false)
		if reply.heal and beat>.48 and beat<.87:
			trail(location(actors[0]),location(actors[1]),smoothstep(.48,.78,beat),HEAL,true)
	for i in actors.size():
		var a:=actors[i]
		if not a.alive:continue
		var pt:=location(a)
		var u:=smoothstep(a.time,a.time+.40,beat)
		if u>0. and u<1. and (a.dealt or a.dead):
			var power:=1.33 if heavy or a.dead else 1.
			for j in 13:
				var dir:=Vector2.from_angle(float(j)*2.39996)
				var start:=pt+dir*(42.+u*power*(66.+j%5*10.))
				var end:=start+dir*(1.-u)*power*(28.+j%3*13.)
				ink.draw_line(start,end,Color(tint,1.-u),5.,true)
			if flash:ink.draw_arc(pt,16.+132.*u,0.,TAU,56,Color(tint,.76*(1.-u)),6.,true)
			if heavy and full:
				for side in [-1,1]:
					var axis:=Vector2(.86,side*.5).normalized()
					var tip:=pt+axis*158.
					var tail:=pt-axis*158.
					var mid:=tail.lerp(tip,sqrt(u))
					var w:=axis.orthogonal()*(9.-7.*u)
					ink.draw_colored_polygon(PackedVector2Array([tail,mid+w,tip,mid-w]),Color(tint,.78*(1.-u)))
					ink.draw_line(mid-axis*45.,mid+axis*45.,Color(Color.WHITE,1.-u),3.,true)
		if a.dead and full:
			var crack:float=a.time+.075
			Finish.scatter(ink,pt,(beat-crack)/(1.-crack),art,excess,stage==null,actors.size()>1)
		if beat<=.48 or a.dead:continue
		var v:=smoothstep(.48,.88,beat)
		var radius:=(103. if full else 56.)*v
		if reply.block and (actors.size()==1 or i==1):
			var col:=ICE if not reply.echo else VIOLET
			barrier(pt+Vector2(0,40 if full else 19),radius*.86,col,f*v,0.)
		if a.action=="interrupt21":
			var mark:=pt+Vector2(0,-radius*.82)
			for side in [-1,1]:
				var arm:=Vector2(1.,side)*radius*.21
				ink.draw_line(mark-arm,mark+arm,Color(HEAL,v*f),7.,true)
		if a.action=="fuse":
			for j in 6:
				var dir:=Vector2.from_angle(j*PI/3.+beat*2.)
				var c:=pt+dir*(radius+27.)
				ink.draw_circle(c,9.,Color(GOLD,f*v))
				ink.draw_line(c-dir*23.,c+dir*11.,Color(GOLD,f*v),5.,true)
		if a.restore:
			for j in 3:
				var c:=pt+Vector2((j-1)*73.,-28.-v*(87.+j%2*42.))
				for dir in [Vector2.RIGHT,Vector2.UP]:ink.draw_line(c-dir*12.,c+dir*12.,Color(HEAL,v*f),6.,true)
		if reply.tax and not i:
			for j in mini(3,reply.tax):
				var t:=smoothstep(.45+.06*j,.91+.03*j,beat)
				var c:=pt+Vector2(133.*(1.-t),31.-sin(t*PI)*99.)
				ink.draw_circle(c,17.,Color(GOLD,f),true,-1.,true)
				ink.draw_arc(c,11.,0.,TAU,24,Color("88521e",f),3.,true)
		if art=="boss2" and a.action:
			for j in 12:
				var dir:=Vector2.from_angle(j*PI/6.)
				ink.draw_line(pt+dir*radius,pt+dir*radius*.86,Color(GOLD,v*f),4.,true)
			ink.draw_line(pt,pt+Vector2.from_angle(-PI*.5+v*PI)*radius*.82,Color(GOLD,v*f),5.,true)
