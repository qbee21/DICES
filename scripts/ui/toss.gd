extends RefCounted

# Cosmetic only. Values, ownership and the run's random streams live in DiceRun.
const AREA:=Rect2(554,482,1212,211)
const GAP:=Vector2(171,183)
const STEPS:=80
var rng:=RandomNumberGenerator.new()
var centers:Array[Vector2]=[]
var yaw:Array[float]=[]
var flights:Array[Dictionary]=[]
var paths:Array[PackedVector3Array]=[]
var contacts:Array[Vector3]=[]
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
					var here:=AREA.position+Vector2(rng.randf(),rng.randf())*AREA.size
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
			winners[i]=AREA.position+Vector2((lane+rng.randf_range(.36,.64))*AREA.size.x/count,rng.randf()*AREA.size.y)
	centers=winners
	for i in count:
		if not held&(1<<i):yaw[i]=rng.randf_range(-.52,.52)

func throw_dice(rolls:int,count:int,held:int)->void:
	serial=rolls
	scatter(count,held)
	flights.clear()
	paths.clear()
	contacts.clear()
	var hand:=rng.randf_range(901.,1425.)
	var side:=rng.randf_range(-93.,93.)
	for i in count:
		paths.append(PackedVector3Array())
		if held&(1<<i):
			flights.append({})
			continue
		var start:=Vector2(hand+(centers[i].x-1160.)*.34+rng.randf_range(-66.,66.),rng.randf_range(993.,1135.))
		var delay:=rng.randf_range(0.,.09)
		var land:=rng.randf_range(.39,.55)
		var bounce:=rng.randf_range(.29,.41)
		var apex:=rng.randf_range(2.7,4.35)
		var axis:=Vector3(1,rng.randf_range(-.72,.72),(centers[i].x-start.x)/470.).normalized()
		var flight:={"start":start,"delay":delay,"land":land,"bounce":bounce,"apex":apex,
			"curve":side+rng.randf_range(-58,58),"axis":axis,"spin":rng.randf_range(6.6,11.8)}
		flights.append(flight)
		var time:=land
		var span:=land*bounce
		var energy:=rng.randf_range(.73,1.)
		for k in 3:
			contacts.append(Vector3(delay+time*(1.-delay),energy,centers[i].x))
			time+=span
			span*=bounce
			energy*=.51
	contacts.sort_custom(func(a,b):return a.x<b.x)
	# Sample the whole short toss on a fixed clock, including low corner contacts.
	# Display and audio use the same timeline regardless of the render frame rate.
	for step in STEPS+1:
		var t:=float(step)/STEPS
		for i in count:paths[i].append(sample(i,t))
		separate(step,held)
	# Distribute a glancing deflection over adjacent samples instead of snapping
	# to opposite sides of an obstacle as the closest-point direction changes.
	for pass_id in 3:
		for i in count:
			if held&(1<<i):continue
			var input:=paths[i].duplicate()
			for k in range(1,STEPS):
				var smooth:=Vector3.ZERO
				for j in range(-4,5):smooth+=input[clampi(k+j,0,STEPS)]*(5-abs(j))
				smooth/=25.
				smooth.z=input[k].z
				paths[i][k]=smooth
		if pass_id<2:
			for k in range(1,STEPS):separate(k,held)

func phase(i:int,t:float)->float:
	var offset:float=flights[i].delay
	return clampf((t-offset)/(1.-offset),0.,1.)

func sample(i:int,t:float)->Vector3:
	var d:=flights[i]
	var dest:=centers[i]
	if not d:return Vector3(dest.x,dest.y,0)
	var u:=phase(i,t)
	var span:float=d.land
	var h:=0.
	var elapsed:=u
	var peak:float=d.apex
	for k in 3:
		if elapsed<span:
			var f:=elapsed/span
			h=4.*f*(1.-f)*peak
			break
		elapsed-=span
		span*=d.bounce
		peak*=d.bounce*d.bounce
	# Forward speed is continuous at the first contact, then friction slows the slide.
	var p:=1.-pow(1.-u,2.52)
	var start:Vector2=d.start
	var at:=start.lerp(dest,p)
	at.x+=sin(PI*p)*d.curve
	return Vector3(at.x,at.y,h)

func separate(step:int,held:int)->void:
	for i in paths.size():
		for j in i:
			var a:=paths[i][step]
			var b:=paths[j][step]
			var delta:=Vector2(a.x-b.x,a.y-b.y)
			var depth:=Vector3(delta.x,delta.y,(a.z-b.z)*100.).length()
			if depth>=146. or depth<.001:continue
			var shift:=delta.normalized()*minf(52.,146.-depth)
			var push:=Vector3(shift.x,shift.y,0)
			var fixed_a:=bool(held&(1<<i))
			var fixed_b:=bool(held&(1<<j))
			if not fixed_a:paths[i][step]=a+push*(1. if fixed_b else .5)
			if not fixed_b:paths[j][step]=b-push*(1. if fixed_a else .5)

func position(i:int,t:float)->Vector3:
	var p:=clampf(t,0.,1.)*STEPS
	var k:=mini(floori(p),STEPS-1)
	return paths[i][k].lerp(paths[i][k+1],p-k)

func rotation(i:int,t:float)->Basis:
	var d:=flights[i]
	var u:=phase(i,t)
	var tail:=pow(1.-u,1.66)
	var rock:=.085*sin((u-.71)*48.)*smoothstep(.68,.76,u)*(1.-smoothstep(.77,1.,u))
	return Basis(d.axis,tail*d.spin+rock)
