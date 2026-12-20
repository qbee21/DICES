extends SceneTree
const Toss=preload("res://scripts/ui/toss.gd")
const Foley=preload("res://scripts/audio/foley.gd")
const DataSource=preload("res://scripts/core/data.gd")
const Surface=Toss.Surface

var checks:=0
var bad:=0

func verify(ok:bool,msg:String)->void:
	checks+=1
	if not ok:
		if bad<6:print("FAIL ",msg)
		bad+=1

func throws()->void:
	var t:=Toss.new()
	t.rng.seed=341
	var dice:Array=[]
	for i in 5:dice.append(DataSource.die(i))
	var bumped:=0
	var bounced:=0
	var max_step:=0.
	var profiles:={}
	for count in [4,5]:
		t.ensure(42,0,count)
		for k in 160:
			var held:int=k%((1<<count)-1)
			for i in count:dice[i].trait_id=(k+3*i)%26
			var state:=dice.duplicate(true)
			var old:=t.centers.duplicate()
			var turns:=t.yaw.duplicate()
			t.throw_dice(k+1,count,held,dice)
			verify(dice==state,"did not write gameplay state")
			var free:=0
			var expected:=[]
			var origin:=Rect2()
			for i in count:
				if held&(1<<i):
					verify(t.centers[i]==old[i] and t.yaw[i]==turns[i] and not t.flights[i],"anchored")
					continue
				var d:=t.flights[i]
				var material:=Surface.for_die(dice[i])
				profiles[material]=true
				for tap in 3:expected.append(material)
				var start:=t.position(i,0.)
				var xy:=Vector2(start.x,start.y)
				origin=origin.expand(xy) if free else Rect2(xy,Vector2.ZERO)
				free+=1
				bumped+=int(d.bump)
				bounced+=int(d.rail)
				verify(d.material==material and is_equal_approx(d.mass,Surface.RESPONSE[material].x),"profile")
				var ok:=true
				for j in range(1,Toss.STEPS+1):
					var p:=t.paths[i][j]
					var prior:=t.paths[i][j-1]
					max_step=maxf(max_step,p.distance_to(prior))
					if p.z<0. or p.x<Toss.AREA.position.x-.01 or p.x>Toss.AREA.end.x+.01 or p.y<Toss.AREA.position.y-.01:ok=false
				var stop:=t.position(i,1.)
				verify(ok and stop.z==0. and Vector2(stop.x,stop.y)==t.centers[i],"rails, floor, final landing")
				verify(t.rotation(i,1.).is_equal_approx(Basis.IDENTITY) and is_zero_approx(t.spin_2d(i,1.)),"same upright finish")
				for j in i:
					var v:Vector2=(t.centers[j]-t.centers[i]).abs()
					verify(v.x>=Toss.GAP.x or v.y>=Toss.GAP.y,"legible at rest")
			verify(origin.size.x<500. and origin.size.y<163.,"one hand")
			var prev:=-1.
			var valid:=true
			for c in t.contacts:
				if c.x<prev or c.x>=1. or c.y<=0. or c.z<=0.:valid=false
				expected.erase(int(c.w))
				prev=c.x
			verify(t.contacts.size()==3*free and expected.is_empty() and valid,"contact chronology and source")
	verify(profiles.size()==Surface.RESPONSE.size(),"all profiles reached")
	verify(bumped>0 and bounced>0 and max_step<55.,"collisions and continuous flight")
	print("Die contacts on ",bumped," moving dice, rail contacts on ",bounced,", maximum step ",max_step)

func sounds()->void:
	var sample:=Foley.new()
	var hashes:={}
	var largest:=0
	for k in Surface.RESPONSE.size():
		var singles:Array[Vector4]=[Vector4(.43,.88,1314.,k),Vector4(.62,.42,1314.,k),Vector4(.75,.24,1314.,k)]
		for seconds in [0.,.19,.5166]:
			sample.rng.seed=7
			sample.last=-1
			var sound:=sample.mix(singles,seconds)
			var pcm:=sound.data
			verify(sound.stereo and sound.mix_rate==24000 and pcm.size()==ceili((maxf(.16,seconds)+.105)*24000)*4,"duration and format")
			var peak:=0
			var channels:=Vector2.ZERO
			for i in pcm.size()>>2:
				var left:=absi(pcm.decode_s16(i*4))
				var right:=absi(pcm.decode_s16(i*4+2))
				peak=maxi(peak,maxi(left,right))
				channels+=Vector2(left,right)
			verify(peak>1000 and peak<=15500 and channels.y>channels.x,"bounded peak and right pan")
			if seconds>.5:
				if "--samples" in OS.get_cmdline_user_args():sound.save_to_wav("res://.tools/contact18_%d.wav"%k)
				hashes[hash(pcm)]=true
			largest=maxi(largest,peak)
	verify(hashes.size()==Surface.RESPONSE.size(),"each material produces distinct PCM")
	var stack:Array[Vector4]=[]
	for i in 15:stack.append(Vector4(.43,1.,821.,i%8))
	var data:=sample.mix(stack,.19).data
	for j in data.size()>>1:largest=maxi(largest,absi(data.decode_s16(j*2)))
	verify(largest<=15500,"coincident impacts normalized")
	print("Material mixes ",hashes.size(),", maximum amplitude ",largest)

func _initialize()->void:
	throws()
	sounds()
	print("Impacts18 ",checks," checks, ",bad," failures")
	quit(int(bad>0))
