extends RefCounted

# Short mono instruments. Cache one sample per cue and vary its playback,
# so a long chain of relics costs no additional synthesis or timers.
const RATE:=24000
const LENGTHS:={"chest":.45,"hammer":.32,"boss":.55,"reward":.38,"break":.35,
	"combo":.22,"relic":.16,"charge":.20,"slam":.31}
const STEPS:=[0,2,4,7,9,12,14,16] # G major pentatonic against the cello loop.
var cache:Dictionary={}
var noise:=RandomNumberGenerator.new()

static func pitch(kind:String,step:int,strength:float)->float:
	match kind:
		"relic":return pow(2.,float(STEPS[clampi(step,0,STEPS.size()-1)])/12.)
		"slam":return lerpf(1.13,.87,strength)
		"hammer":return [1.,.96,1.04][posmod(step,3)]
		"charge":return lerpf(1.,1.16,strength)
	return 1.

# Damped partial with linear frequency sweep. Attack and release avoid hard edges.
func tone(out:PackedFloat32Array,at:float,hz:float,level:float,decay:float,
		attack:float=.003,sweep:float=0.)->void:
	var start:=roundi(at*RATE)
	var length:=mini(out.size()-start,roundi(decay*6.*RATE))
	var phase:=0.
	var delta:=TAU*hz/RATE
	var acceleration:=TAU*sweep/(RATE*RATE)
	var damp:=exp(-1./(decay*RATE))
	var rise:=1./(attack*RATE)
	for i in length:
		out[start+i]+=level*sin(phase)*minf(1.,i*rise)
		phase+=delta
		delta+=acceleration
		level*=damp

# Low-passed, short contact sounds. This local noise sequence is per clip.
func tap(out:PackedFloat32Array,at:float,level:float,decay:float,cutoff:float)->void:
	var start:=roundi(at*RATE)
	var low:=0.
	var damp:=exp(-1./(decay*RATE))
	for i in mini(out.size()-start,roundi(decay*6.*RATE)):
		low=lerpf(low,noise.randf_range(-1.,1.),cutoff)
		out[start+i]+=low*level*minf(1.,i/22.)
		level*=damp

func clip(kind:String)->AudioStreamWAV:
	if not LENGTHS.has(kind):return null
	if cache.has(kind):return cache[kind]
	var out:=PackedFloat32Array()
	out.resize(roundi(RATE*LENGTHS[kind]))
	noise.seed=kind.hash()
	match kind:
		"chest":
			# Brass latch, wooden catch, then a soft open fifth.
			tap(out,0.,.77,.013,.33)
			tone(out,.004,740.,.22,.024)
			tone(out,.054,155.,.72,.035)
			tap(out,.057,1.3,.019,.12)
			tone(out,.106,392.,.36,.108,.011)
			tone(out,.156,587.33,.27,.092,.012)
			tone(out,.206,784.,.16,.077,.011)
		"hammer":
			tap(out,0.,1.6,.019,.26)
			tone(out,0.,118.,.75,.034)
			tone(out,.003,482.,.43,.068)
			tone(out,.003,908.,.22,.084)
			tone(out,.004,1488.,.11,.042)
			tap(out,.107,.63,.014,.20)
		"boss":
			tone(out,0.,112.,.71,.19,.021,-54.)
			tone(out,.04,165.,.51,.21,.066,-78.)
			tone(out,.11,201.,.35,.17,.052,-113.)
			tap(out,.10,1.8,.14,.045)
		"reward":
			for j in 4:
				tap(out,j*.049,.59,.010,.27)
				tone(out,j*.049,[392.,493.88,587.33,784.][j],.40,.065)
				tone(out,j*.049,943.+j*116.,.10,.021)
		"break":
			tone(out,0.,198.,.55,.026)
			tap(out,0.,1.6,.021,.24)
			for j in 6:
				var at:=.038+j*.038
				tap(out,at,.88-j*.1,.015,.32)
				tone(out,at,noise.randf_range(252.,676.),.27-j*.031,.022)
		"combo":
			tone(out,0.,196.,.50,.058)
			tone(out,.013,293.66,.35,.049)
			tone(out,.036,392.,.23,.061)
			tap(out,0.,.39,.012,.22)
		"relic":
			tone(out,0.,294.,.41,.039)
			tone(out,.002,589.,.18,.026)
			tone(out,.002,915.,.064,.015)
			tap(out,0.,.37,.009,.21)
		"charge":
			tone(out,0.,117.,.52,.24,.155,975.)
			tone(out,.011,232.,.24,.21,.14,1960.)
		"slam":
			# Low body under the existing shield, hit and fracture contacts.
			tone(out,0.,106.,.75,.08,.005,-180.)
			tone(out,0.,213.,.37,.05,.004,-365.)
			tap(out,.032,1.16,.046,.078)
	var data:=PackedByteArray()
	data.resize(out.size()*2)
	for i in out.size():
		var release:=minf(1.,(out.size()-1-i)/(RATE*.018))
		data.encode_s16(i*2,roundi(10600.*tanh(out[i])*release))
	var sample:=AudioStreamWAV.new()
	sample.mix_rate=RATE
	sample.format=AudioStreamWAV.FORMAT_16_BITS
	sample.data=data
	cache[kind]=sample
	return sample
