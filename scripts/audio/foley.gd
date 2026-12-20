extends RefCounted

# Pre-mix the hand and felt contacts into one sample-accurate sound per throw.
# No timer callbacks, no audio nodes per die, no dependency on gameplay RNG.
const RATE:=24000
const HAND=preload("res://assets/sfx/roll.wav")
const HITS=[
	preload("res://assets/sfx/tap0.wav"),preload("res://assets/sfx/tap1.wav"),
	preload("res://assets/sfx/tap2.wav"),preload("res://assets/sfx/tap3.wav"),
	preload("res://assets/sfx/tap4.wav"),preload("res://assets/sfx/tap5.wav")
]
const Surface=preload("res://scripts/audio/impact_profile.gd")
# Short, inharmonic impact modes. Each row is resonant frequency (Hz),
# amplitude, exponential decay (seconds) and onset delay (seconds).
const MODES:=[
	[],
	[[118,.76,.019,0.],[257,.64,.012,0.],[641,.37,.009,.001],[1582,.19,.012,.002]],
	[[455,.22,.006,0.],[1323,.54,.014,.001],[2481,.22,.019,0.],[3083,.18,.009,.004]],
	[[269,.61,.013,0.],[921,.36,.011,.002],[1807,.33,.019,.001],[2346,.19,.018,.009]],
	[[216,.54,.008,0.],[734,.47,.005,.009],[1084,.45,.004,.018],[631,.39,.005,.033]],
	[[146,.71,.011,0.],[336,.37,.007,.002],[593,.22,.003,.022]],
	[[563,.46,.008,.001],[1182,.33,.005,.01],[1835,.24,.004,.023]],
	[[99,.75,.023,0.],[249,.36,.018,.001],[530,.21,.019,.005]]
]
var rng:=RandomNumberGenerator.new()
var last:=-1
var hits:Array[PackedFloat32Array]=[]
var hand:PackedFloat32Array
var timbres:Array[PackedFloat32Array]=[]

func _init()->void:
	rng.randomize()
	hand=mono(HAND)
	for hit in HITS:hits.append(mono(hit))
	for profile in MODES.size():timbres.append(timbre(profile))

func mono(wav:AudioStreamWAV)->PackedFloat32Array:
	var data:=wav.data
	var out:=PackedFloat32Array()
	out.resize(data.size()>>1)
	for i in out.size():out[i]=data.decode_s16(i*2)
	return out

func timbre(profile:int)->PackedFloat32Array:
	var data:=PackedFloat32Array()
	if profile==Surface.BONE:return data
	data.resize(roundi(.092*RATE))
	for mode in MODES[profile]:
		var start:=roundi(float(mode[3])*RATE)
		var end:=mini(data.size(),start+roundi(float(mode[2])*RATE*5.))
		var rate:float=TAU*mode[0]/RATE
		var decay:=exp(-1./(float(mode[2])*RATE))
		var strength:float=mode[1]
		for i in range(start,end):
			data[i]+=strength*sin(rate*(i-start))*minf(1.,(i-start)/14.)
			strength*=decay
	if profile in [Surface.ARC,Surface.FIRE,Surface.GEARS]:
		# Rounded noise bursts for tiny embers, static or the teeth of a ratchet.
		var noise:=RandomNumberGenerator.new()
		noise.seed=993712+profile
		var clicks:Array=[.009,.018,.033] if profile==Surface.GEARS else [.006,.012,.026,.043,.061]
		var decay:=.983 if profile==Surface.FIRE else .97
		for at in clicks:
			var start:=roundi(float(at)*RATE)
			var level:=noise.randf_range(.66,1.26)
			var low:=0.
			for i in range(start,start+290):
				low=lerpf(low,noise.randf_range(-1.,1.),.38)
				data[i]+=low*level*minf(1.,(i-start)/7.)
				level*=decay
	for i in data.size():data[i]*=minf(1.,(data.size()-i-1)/166.)
	return data

func layer(out:PackedFloat32Array,source:PackedFloat32Array,time:float,gain:float,pan:float)->void:
	var at:=roundi(time*RATE)*2
	var l:=gain*sqrt(1.-pan)
	var r:=gain*sqrt(1.+pan)
	for v in source:
		out[at]+=v*l
		out[at+1]+=v*r
		at+=2

func mix(contacts:Array[Vector4],seconds:float)->AudioStreamWAV:
	var duration:=maxf(.16,seconds)
	var track:=PackedFloat32Array()
	track.resize(ceili((duration+.105)*RATE)*2)
	var count:=maxf(1.,contacts.size()/3.)
	var level:=.92/pow(count,.28)
	layer(track,hand,0.,.39+.10*count,0.)
	for impact in contacts:
		last=(last+rng.randi_range(1,HITS.size()-1))%HITS.size()
		var pan:=clampf((impact.z-1160.)/1570.,-.4,.4)
		var strength:=level*impact.y
		var onset:=impact.x*duration
		var index:=int(impact.w)
		if index==Surface.BONE:
			layer(track,hits[last],onset,strength,pan)
		else:
			layer(track,hits[last],onset,strength*.54,pan)
			if impact.y>.21:
				layer(track,timbres[index],onset,strength*5790.,pan)
	var pcm:=PackedByteArray()
	pcm.resize(track.size()*2)
	var peak:=15500.
	for amplitude in track:peak=maxf(peak,absf(amplitude))
	var normalize:=15500./peak
	for i in track.size():pcm.encode_s16(i*2,roundi(track[i]*normalize))
	var stream:=AudioStreamWAV.new()
	stream.format=AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate=RATE
	stream.stereo=true
	stream.data=pcm
	return stream

# Short non-tonal transients. Cache the three sounds outside the roll mixer.
enum Contact { HIT, HEAVY, SHIELD }
var contact_cache:Dictionary={}

func contact(kind:int)->AudioStreamWAV:
	if contact_cache.has(kind):return contact_cache[kind]
	var random:=RandomNumberGenerator.new()
	random.seed=8305+kind
	var shield:=kind==Contact.SHIELD
	var deep:=kind==Contact.HEAVY
	var length:=roundi(RATE*(.19 if deep else .13))
	var pcm:=PackedByteArray()
	pcm.resize(length*2)
	var low:=0.
	var fast:=0.
	var body:=0.
	var rate:=.046 if deep else (.137 if shield else .077)
	for i in length:
		var t:=float(i)/RATE
		var noise:=random.randf_range(-1.,1.)
		low=lerpf(low,noise,rate)
		body=lerpf(body,low,.057)
		fast=lerpf(fast,noise,.36)
		var pulse:=(low-body)*3.1*exp(-t*42.)
		var air:=(fast-low)*.44*exp(-t*85.)
		var weight:=body*(5. if deep else 2.8)*exp(-t*22.)
		if shield:
			var snap:=maxf(0.,1.-absf(t-.034)*56.)
			air+=(fast-low)*snap*.57
			pulse+=low*snap*.97
		var edge:=minf(1.,i/22.)*minf(1.,(length-i-1)/179.)
		pcm.encode_s16(i*2,roundi(tanh(pulse+air+weight)*edge*(11400. if deep else 9300.)))
	var clip:=AudioStreamWAV.new()
	clip.mix_rate=RATE
	clip.format=AudioStreamWAV.FORMAT_16_BITS
	clip.data=pcm
	contact_cache[kind]=clip
	return clip

# Short filtered noise bursts at the moment of fracture. Independent of dice RNG.
enum Break { WOOD, METAL, ICE }
var break_cache:Dictionary={}

func fracture(kind:int)->AudioStreamWAV:
	if break_cache.has(kind):return break_cache[kind]
	var rng_fx:=RandomNumberGenerator.new()
	rng_fx.seed=6124+kind
	var samples:=PackedFloat32Array()
	samples.resize(roundi(.24*RATE))
	var offsets:Array=[
		[.0,.021,.036,.091,.132],
		[.0,.013,.046,.078,.147],
		[.0,.009,.023,.039,.065,.09,.124,.153,.178]
	][kind]
	for j in offsets.size():
		var at:=roundi(float(offsets[j])*RATE)
		var decay:=rng_fx.randf_range(.006,.018)
		var strength:=1./(1.+.27*j)
		var rate:=rng_fx.randf_range(.15,.23) if kind==Break.WOOD else rng_fx.randf_range(.37,.6)
		var low:=0.
		var body:=0.
		var prev:=0.
		var prev2:=0.
		var damp:=.934 if kind==Break.METAL else .84
		var pole:=2.*damp*cos(rng_fx.randf_range(.21,.56))
		for i in mini(roundi(decay*5.*RATE),samples.size()-at):
			low=lerpf(low,rng_fx.randf_range(-1.,1.),rate)
			body=lerpf(body,low,.11)
			var value:=low-body
			match kind:
				Break.WOOD:value=value*1.6+body*1.7
				Break.ICE:value-=body*.65
				Break.METAL:
					var resonant:=value+pole*prev-damp*damp*prev2
					prev2=prev
					prev=resonant
					value=.17*resonant+.6*value
			samples[at+i]+=value*strength*minf(1.,i/17.)*exp(-i/(decay*RATE))
	var pcm:=PackedByteArray()
	pcm.resize(samples.size()*2)
	for i in samples.size():
		var edge:=minf(1.,(samples.size()-i-1)/180.)
		pcm.encode_s16(i*2,roundi(tanh(samples[i])*edge*7900.))
	var clip:=AudioStreamWAV.new()
	clip.mix_rate=RATE
	clip.format=AudioStreamWAV.FORMAT_16_BITS
	clip.data=pcm
	break_cache[kind]=clip
	return clip

# A struck low note, then a glassy fifth on the score pop.
var chime:AudioStreamWAV

func reveal()->AudioStreamWAV:
	if chime:return chime
	var pcm:=PackedByteArray()
	var length:=roundi(RATE*.42)
	pcm.resize(length*2)
	for i in length:
		var t:=float(i)/RATE
		var hit:=sin(TAU*(146.*t+.94*(1.-exp(-t*48.))))*exp(-t*30.)
		var tone:=hit*.68
		for note in 2:
			var age:=t-.092*note
			if age<0.:continue
			var phase:=TAU*age*(784. if note else 523.25)
			var body:=sin(phase)+.29*sin(phase*2.01)+.12*sin(phase*3.97)
			tone+=body*minf(1.,age*430.)*exp(-age*(14. if note else 22.))*.54
		var edge:=minf(1.,(length-i-1)/320.)
		pcm.encode_s16(i*2,roundi(tanh(tone)*edge*14300.))
	chime=AudioStreamWAV.new()
	chime.format=AudioStreamWAV.FORMAT_16_BITS
	chime.mix_rate=RATE
	chime.data=pcm
	return chime
