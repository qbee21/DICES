extends RefCounted

# Cosmetic only. Values, ownership and the run's random streams live in DiceRun.
const AREA:=Rect2(554,482,1212,211)
const MOON:=Rect2(338,518,1244,145)
var playfield:=AREA
const GAP:=Vector2(171,183)
const STEPS:=80
var rng:=RandomNumberGenerator.new()
var centers:Array[Vector2]=[]
var yaw:Array[float]=[]
var flights:Array[Dictionary]=[]
var paths:Array[PackedVector3Array]=[]
# Per-die rim position (xy) and release time (z), on the same clock as contacts.
var _releases:Array[Vector3]=[]
# x = fraction of throw, y = strength, z = horizontal pixel, w = contact profile
var contacts:Array[Vector4]=[]
const Surface=preload("res://scripts/audio/impact_profile.gd")
const DIAMETER:=143.
const RAIL_LOSS:=.52
const DT:=1./STEPS
var spins:Array[Array]=[]
var direction:PackedVector2Array
var points:PackedVector2Array
var owner_id:=-1
var serial:=-1

func _init()->void:
	rng.randomize()

func ensure(run_id:int,rolls:int,count:int)->void:
	if owner_id==run_id and serial==rolls and centers.size()==count:return
	owner_id=run_id
	serial=rolls
	scatter(count,0)

func clear_at(p:Vector2,others:Array[Vector2])->bool:
	for other in others:
		var delta:Vector2=(p-other).abs()
		if delta.x<GAP.x and delta.y<GAP.y:return false
	return true

func scatter(count:int,held:int)->void:
	# Leave held dice exactly where they fell. Reject occluded keys and faces.
	var fixed:Array[Vector2]=[]
	if centers.size()!=count:
		held=0
		centers.resize(count)
		yaw.resize(count)
	for i in count:
		if held&(1<<i):fixed.append(centers[i])
	var best:=-INF
	var winners:Array[Vector2]=centers.duplicate()
	for trial in 14:
		var used:=fixed.duplicate()
		var proposal:=centers.duplicate()
		var spread:=Rect2()
		var movement:=0.
		for i in count:
			if not held&(1<<i):
				for attempt in 26:
					var here:=playfield.position+Vector2(rng.randf(),rng.randf())*playfield.size
					if not clear_at(here,used):continue
					proposal[i]=here
					movement+=minf(195.,here.distance_to(centers[i]))
					used.append(here)
					break
			spread=spread.expand(proposal[i]) if i else Rect2(proposal[i],Vector2.ZERO)
		if used.size()!=count:continue
		var quality:=movement+minf(spread.size.x,850.)*.42+minf(spread.size.y,156.)*1.6+rng.randf_range(0,142)
		if quality>best:
			best=quality
			winners=proposal
		if trial>=3 and best>0:break
	# A crowded reroll always has the previous valid positions as a fallback.
	if best==-INF and not held:
		var order:Array[int]=[]
		for i in count:order.append(i)
		for i in count:
			var lane:int=order.pop_at(rng.randi_range(0,order.size()-1))
			winners[i]=playfield.position+Vector2((lane+rng.randf_range(.36,.64))*playfield.size.x/count,rng.randf()*playfield.size.y)
	centers=winners
	for i in count:
		if not held&(1<<i):yaw[i]=rng.randf_range(-.52,.52)

func throw_dice(rolls:int,count:int,held:int,dice:Array=[],releases:Array[Vector3]=[])->void:
	serial=rolls
	_releases=releases.duplicate()
	if centers.size()!=count:held=0
	var previous:=centers.duplicate()
	for trial in 5:
		scatter(count,held)
		simulate(count,held,dice)
		if trial<4 and crowded(previous,held):
			centers=previous.duplicate()
			continue
		break
	for i in count:
		if not held&(1<<i):finish(i)
	contacts.sort_custom(func(a:Vector4,b:Vector4)->bool:return a.x<b.x)

# A hard impact with a held die can send the throw back out of the tray.
# Try another release before showing the animation or scheduling any sound.
func crowded(previous:Array[Vector2],held:int)->bool:
	for i in centers.size():
		if held&(1<<i):continue
		if points[i].distance_to(centers[i])>116.:return true
		if previous.size()==centers.size() and centers[i].distance_to(previous[i])<31.:return true
	return false

func simulate(count:int,held:int,dice:Array)->void:
	flights.clear()
	paths.clear()
	spins.clear()
	contacts.clear()
	points.resize(count)
	direction.resize(count)
	# Throw from a shared hand. The scatter is an aim, not a destination.
	var hand:=Vector2(playfield.get_center().x+rng.randf_range(-232.,232.),rng.randf_range(1034.,1112.))
	for i in count:
		var path:=PackedVector3Array()
		path.resize(STEPS+1)
		paths.append(path)
		spins.append([])
		if held&(1<<i):
			flights.append({})
			points[i]=centers[i]
			direction[i]=Vector2.ZERO
			path.fill(Vector3(points[i].x,points[i].y,0.))
			continue
		var material:=Surface.for_die(dice[i]) if i<dice.size() else Surface.BONE
		launch(i,hand,material)
	# Fixed time base shared by 2D and 3D rendering and the pre-mixed audio.
	for step in range(1,STEPS+1):
		advance(step,held)
		bump(step,held)
		for i in count:
			if held&(1<<i):continue
			var track:=paths[i]
			track[step]=Vector3(points[i].x,points[i].y,track[step].z)
	arrange(held)

func launch(i:int,hand:Vector2,material:int)->void:
	var surface:Vector3=Surface.RESPONSE[material]
	var dest:=centers[i]
	var start:Vector2
	var delay:float
	var duration:=1.
	if _releases:
		var release:=_releases[i]
		start=Vector2(release.x,release.y)
		delay=release.z
		duration=1.-delay
	else:
		start=hand+Vector2((dest.x-playfield.get_center().x)*.29+rng.randf_range(-69.,69.),rng.randf_range(-81.,81.))
		delay=rng.randf_range(0.,.079)
	var land:=rng.randf_range(.40,.51)*duration
	var bounce:=surface.y*rng.randf_range(.91,1.04)
	var friction:=surface.z*rng.randf_range(.92,1.08)
	var aim:=dest+Vector2(rng.randf_range(-95.,95.),rng.randf_range(-74.,53.))
	var speed:=(aim-start)/(land+(1.-delay-land)*friction*.5)
	points[i]=start
	direction[i]=speed
	var d:={"delay":delay,"land":delay+land,"friction":friction,"mass":surface.x,
		"spin":rng.randf_range(7.,10.4)/sqrt(surface.x),"twist":rng.randf_range(-3.7,3.7),
		"material":material,"hits":[],"collision":Vector3.ZERO,"entered":false,"rail":false,"bump":false}
	flights.append(d)
	# Three ballistic arcs under the same gravity. Each bounce loses a
	# fraction of incident velocity, so the peak falls with its square.
	var span:=land
	var elapsed:=delay
	var peak:=16.*span*span/(duration*duration)
	var path:=paths[i]
	path[0]=Vector3(start.x,start.y,0.)
	var next:=1
	for k in 3:
		while next<=STEPS and next*DT<elapsed+span:
			var u:=maxf(0.,next*DT-elapsed)/span
			path[next]=Vector3(0.,0.,4.*u*(1.-u)*peak)
			next+=1
		elapsed+=span
		d.hits.append(Vector4(elapsed,span/duration*1.89*pow(surface.x,.23),0.,material))
		span*=bounce
		peak*=bounce*bounce

func advance(step:int,held:int)->void:
	var now:=step*DT
	for i in flights.size():
		if held&(1<<i):continue
		var d:=flights[i]
		var launch_time:float=d.delay
		if now<=launch_time:continue
		var dt:=minf(DT,now-launch_time)
		var land:float=d.land
		var v:=direction[i]
		if now>land:
			# Sliding and end-over-end rolling on cloth. Damping ramps to
			# rest at the end of the throw even in a short animation.
			if now-DT<=land:v*=d.friction
			v*=maxf(0.,(1.-now)/(1.-now+DT))
		var p:=points[i]+v*dt
		if p.y<=playfield.end.y:d.entered=true
		var bounced:=0.
		if p.x<playfield.position.x or p.x>playfield.end.x:
			if (p.x<playfield.position.x)==(v.x<0.):
				bounced=absf(v.x)
				v.x*=-RAIL_LOSS
			p.x=clampf(p.x,playfield.position.x,playfield.end.x)
		if p.y<playfield.position.y or (d.entered and p.y>playfield.end.y):
			if (p.y<playfield.position.y)==(v.y<0.):
				bounced=maxf(bounced,absf(v.y))
				v.y*=-RAIL_LOSS
			p.y=clampf(p.y,playfield.position.y,playfield.end.y)
		if bounced>110.:
			d.rail=true
			impact(i,now,bounced,p.x)
		points[i]=p
		direction[i]=v

func impact(i:int,time:float,speed:float,x:float)->void:
	var d:=flights[i]
	var strength:=minf(.86,speed*.00074)
	if strength>d.collision.y and time<.94:
		d.collision=Vector3(time,strength,x)

func bump(step:int,held:int)->void:
	var now:=step*DT
	if now<.095:return
	for i in flights.size():
		for j in i:
			var delta:=points[i]-points[j]
			if delta.length_squared()>=DIAMETER*DIAMETER:continue
			var diameter:=DIAMETER
			if _releases:
				# A die still inside the cup cannot deflect one already in flight.
				var a_scale:=fly_scale(i,now)
				var b_scale:=fly_scale(j,now)
				if not a_scale or not b_scale:continue
				diameter*=.5*(a_scale+b_scale)
			var dz:float=(paths[i][step].z-paths[j][step].z)*100.
			var radius_sq:=diameter*diameter-dz*dz
			if delta.length_squared()>=radius_sq:continue
			var a:=flights[i]
			var b:=flights[j]
			var ia:=0. if held&(1<<i) else 1./float(a.mass)
			var ib:=0. if held&(1<<j) else 1./float(b.mass)
			if ia+ib<=0.:continue
			var n:=delta.normalized() if delta.length_squared()>.01 else Vector2.RIGHT
			# Held dice have zero inverse mass and never leave their anchors.
			var depth:=sqrt(radius_sq)-delta.length()
			var push:=n*minf(depth,14.)/(ia+ib)
			points[i]+=ia*push
			points[j]-=ib*push
			var speed:float=-(direction[i]-direction[j]).dot(n)
			if speed<=0.:continue
			var impulse:=n*(1.+.51)*speed/(ia+ib)
			direction[i]+=ia*impulse
			direction[j]-=ib*impulse
			if speed>106.:
				var x:float=(points[i].x+points[j].x)*.5
				if ia:
					a.bump=true
					impact(i,now,speed,x)
				if ib:
					b.bump=true
					impact(j,now,speed,x)

func arrange(held:int)->void:
	# Leave room for the badge below each die and the full mouse hit box.
	# Nearby free points get priority. Swapping the aims of two free dice
	# is allowed, but never changes their physical die ids or values.
	var fixed:Array[Vector2]=[]
	var order:Array[int]=[]
	for i in centers.size():
		if held&(1<<i):fixed.append(centers[i])
		else:order.append(i)
	var best:=INF
	var winners:=centers.duplicate()
	for trial in 8:
		var used:=fixed.duplicate()
		var proposal:=centers.duplicate()
		var score:=0.
		for index in order:
			var p:=points[index].clamp(playfield.position,playfield.end)
			if not clear_at(p,used):
				var gap:=INF
				var found:=Vector2.ZERO
				for anchor in used:
					for side in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]:
						var candidate:Vector2=(anchor+side*(GAP+Vector2.ONE)).clamp(playfield.position,playfield.end)
						if candidate.distance_squared_to(p)<gap and clear_at(candidate,used):
							gap=candidate.distance_squared_to(p)
							found=candidate
				if gap==INF:break
				p=found
			score+=p.distance_squared_to(points[index])
			proposal[index]=p
			used.append(p)
		if used.size()==centers.size() and score<best:
			winners=proposal
			best=score
			if best<3600.:break
		if order.size()<2:break
		var j:=rng.randi_range(1,order.size()-1)
		var tmp:=order[0]
		order[0]=order[j]
		order[j]=tmp
	centers=winners

func finish(i:int)->void:
	var path:=paths[i]
	var d:=flights[i]
	var adjustment:=centers[i]-points[i]
	var onset:=clampf(.82-adjustment.length()*.0018,.26,.7)
	if _releases:onset=maxf(onset,d.delay)
	var arc_scale:=1.
	for step in STEPS:
		var p:=path[step]
		var weight:=smoothstep(onset,1.,step*DT)
		var xy:=Vector2(p.x,p.y)+weight*adjustment
		xy.x=clampf(xy.x,playfield.position.x,playfield.end.x)
		xy.y=maxf(xy.y,playfield.position.y)
		# An early deflection can carry the apex close to the back rail.
		# Keep the shell in frame by scaling the full arc, never clipping its peak.
		if _releases and p.z>0.:
			arc_scale=minf(arc_scale,(xy.y-460.)/(31.*p.z))
		path[step]=Vector3(xy.x,xy.y,p.z)
	if arc_scale<1.:
		for step in STEPS:path[step].z*=arc_scale
	path[STEPS]=Vector3(centers[i].x,centers[i].y,0.)
	# Reconstruct spin backwards from the prescribed final face. Once on
	# the cloth, translation and rotation are coupled like a rolling wheel.
	var rot:=Basis.IDENTITY
	var frames:=spins[i]
	var angles:=PackedFloat32Array()
	angles.resize(STEPS+1)
	var sign_2d:float=1. if centers[i].x<path[0].x else -1.
	frames.resize(STEPS+1)
	frames[STEPS]=rot
	for step in range(STEPS-1,-1,-1):
		var diff:=path[step+1]-path[step]
		var forward:=Vector3(-diff.y,0.,diff.x)
		var left:=maxf(0.,1.-step*DT)
		var twist:float=d.twist*DT*left
		if step*DT<float(d.delay):
			forward=Vector3.ZERO
			twist=0.
		elif step*DT<d.land:
			forward=forward.normalized()*(float(d.spin)*DT/(float(d.land)-float(d.delay)))
		else:forward/=68.
		angles[step]=angles[step+1]+sign_2d*forward.length()+twist
		var axis:=forward+Vector3.UP*twist
		if axis.length_squared()>.000001:rot=Basis(axis.normalized(),axis.length())*rot
		frames[step]=rot
	d.angles=angles
	var hits:Array=d.hits
	# Reserve a bounded number of transients. A loud rail or body impact
	# replaces the quietest floor tap rather than adding another sharp peak.
	for k in hits.size():
		var tap:Vector4=hits[k]
		tap.z=position(i,tap.x).x
		hits[k]=tap
	var hit:Vector3=d.collision
	if hit.y>hits[2].y:hits[2]=Vector4(hit.x,hit.y,hit.z,d.material)
	for tap in hits:contacts.append(tap)

func fly_scale(i:int,t:float)->float:
	if not _releases:return 1.
	var dt:=t-_releases[i].z
	if dt<0.:return 0.
	return .55+.45*smoothstep(0.,.15,dt)

func position(i:int,t:float)->Vector3:
	var p:=clampf(t,0.,1.)*STEPS
	var k:=mini(floori(p),STEPS-1)
	if _releases and k*DT<_releases[i].z:
		# Interpolate only the part of this step after leaving the rim.
		var release:=_releases[i]
		var origin:=Vector3(release.x,release.y,0.)
		if t<=release.z:return origin
		return origin.lerp(paths[i][k+1],(t-release.z)/((k+1)*DT-release.z))
	return paths[i][k].lerp(paths[i][k+1],p-k)

func spin_2d(i:int,t:float)->float:
	if not flights[i]:return 0.
	var q:=clampf(t,0.,1.)*STEPS
	var step:=mini(floori(q),STEPS-1)
	var angles:PackedFloat32Array=flights[i].angles
	return lerpf(angles[step],angles[step+1],q-step)+rock(t)

func rock(t:float)->float:
	var rest:=smoothstep(.72,.86,t)*(1.-smoothstep(.86,1.,t))
	return .11*rest*sin((t-.75)*46.)

func rotation(i:int,t:float)->Basis:
	if not flights[i]:return Basis.IDENTITY
	var q:=clampf(t,0.,1.)*STEPS
	var step:=mini(floori(q),STEPS-1)
	var a:Basis=spins[i][step]
	var b:Basis=spins[i][step+1]
	return Basis(Vector3.RIGHT,rock(t))*a.slerp(b,q-step)
