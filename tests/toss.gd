extends SceneTree
const Toss=preload("res://scripts/ui/toss.gd")
const Foley=preload("res://scripts/audio/foley.gd")
var checks:=0
var bad:=0

func verify(ok:bool,what:String)->void:
	checks+=1
	if not ok:
		if bad<4:print("FAIL ",what)
		bad+=1

func cup_flights()->void:
	var toss:=Toss.new()
	toss.rng.seed=123826
	var releases:Array[Vector3]=[Vector3(787,585,.34),Vector3(930,552,.362),Vector3(1064,574,.39),Vector3(860,648,.42),Vector3(999,615,.47)]
	for field in [Toss.AREA,Toss.MOON]:
		toss.playfield=field
		for n in [4,5]:
			var max_step:=0.
			var top:=INF
			for k in 50:
				toss.throw_dice(k,n,0,[],releases.slice(0,n))
				for i in n:
					var r:=releases[i]
					verify(toss.fly_scale(i,r.z-.001)==0. and is_equal_approx(toss.fly_scale(i,r.z),.55) and toss.fly_scale(i,r.z+.16)==1.,"scale at rim")
					verify(toss.position(i,r.z).is_equal_approx(Vector3(r.x,r.y,0.)),"leave from rim")
					for contact in toss.flights[i].hits:
						verify(contact.x>r.z and contact.x<1.,"contact after release")
					for step in range(1,Toss.STEPS+1):
						var t:=step*Toss.DT
						if t<r.z:continue
						var point:=toss.position(i,t)
						var prev:=toss.position(i,t-Toss.DT)
						top=minf(top,point.y-point.z*31.)
						max_step=maxf(max_step,point.distance_to(prev))
					var p:=toss.centers[i]
					verify(toss.position(i,1.)==Vector3(p.x,p.y,0.) and toss.rotation(i,1.).is_equal_approx(Basis.IDENTITY),"settles upright")
			print("Cup ",n," top ",top," max step ",max_step)
			verify(max_step<55.,"continuous flight from cup")
			verify(top>=459.99,"dice within viewport")
			toss.throw_dice(51,n,1)
			verify(toss.fly_scale(1,0.)==1. and toss.fly_scale(0,0.)==1.,"standard reroll resets cup")

func _initialize()->void:
	cup_flights()
	var toss:=Toss.new()
	toss.rng.seed=123826
	var sample:=Foley.new()
	sample.rng.seed=84256
	var total:=0
	var max_us:=0
	for n in [4,5]:
		toss.ensure(n,0,n)
		var unique:={}
		var max_delta:=0.
		var enough:=0
		for k in 300:
			var held:int=k%((1<<n)-1)
			var before:=toss.centers.duplicate()
			var turns:=toss.yaw.duplicate()
			toss.throw_dice(k+1,n,held)
			var movable:=0
			var ok:=true
			var low:=INF
			var high:=-INF
			for i in n:
				var p:=toss.centers[i]
				low=minf(low,p.y)
				high=maxf(high,p.y)
				var fixed:=bool(held&(1<<i))
				if fixed:ok=ok and p==before[i] and turns[i]==toss.yaw[i]
				else:movable+=1
				var end:=Vector3(p.x,p.y,0.)
				ok=ok and Toss.AREA.grow(.01).has_point(p) and toss.position(i,1.).is_equal_approx(end)
				if fixed:ok=ok and toss.position(i,.5).is_equal_approx(end)
				for j in i:
					var v:Vector2=(toss.centers[j]-p).abs()
					ok=ok and (v.x>=Toss.GAP.x or v.y>=Toss.GAP.y)
				for t in range(1,Toss.STEPS+1):
					var diff:=toss.paths[i][t]-toss.paths[i][t-1]
					var p3:=toss.paths[i][t]
					if p3.y-31.*p3.z<940.:max_delta=maxf(max_delta,Vector2(diff.x,diff.y).length())
			verify(ok,"centers, held, final projection %d %d"%[n,k])
			verify(toss.contacts.size()==3*movable and toss.contacts.back().x<1.,"contact count and order")
			if not held:unique[toss.centers.duplicate()]=true
			if high-low>=90:enough+=1
			if n==5 and k in [0,1,7,15]:
				var start:=Time.get_ticks_usec()
				var sound:=sample.mix(toss.contacts,.5166)
				var cost:=Time.get_ticks_usec()-start
				total+=cost
				max_us=maxi(max_us,cost)
				var data:=sound.data
				var peak:=0
				for b in data.size()>>1:peak=maxi(peak,absi(data.decode_s16(b*2)))
				verify(peak>500 and peak<=15500 and sound.stereo,"pcm headroom")
				if "--samples" in OS.get_cmdline_user_args():sound.save_to_wav("res://.tools/toss%d.wav"%movable)
		verify(max_delta<55.,"no jumps on the visible felt")
		verify(unique.size()>=10 and enough>224,"variation on both axes")
		print("dice ",n," depth variation ",enough,"/300, max step ",max_delta)
	print("foley usec mean ",total/4.," max ",max_us)
	print("Toss ",checks," checks, ",bad," failures")
	quit(1 if bad else 0)
