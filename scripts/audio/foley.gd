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
var rng:=RandomNumberGenerator.new()
var last:=-1

func _init()->void:
	rng.randomize()

func layer(out:PackedFloat32Array,source:AudioStreamWAV,time:float,gain:float,pan:float)->void:
	var at:=roundi(time*RATE)*2
	var data:=source.data
	var l:=gain*sqrt(1.-pan)
	var r:=gain*sqrt(1.+pan)
	for i in data.size()>>1:
		var v:=data.decode_s16(i*2)
		out[at]+=v*l
		out[at+1]+=v*r
		at+=2

func mix(contacts:Array[Vector3],seconds:float)->AudioStreamWAV:
	var duration:=maxf(.16,seconds)
	var track:=PackedFloat32Array()
	track.resize(ceili((duration+.105)*RATE)*2)
	var count:=maxf(1.,contacts.size()/3.)
	var level:=.92/pow(count,.28)
	layer(track,HAND,0.,.39+.10*count,0.)
	for impact in contacts:
		last=(last+rng.randi_range(1,HITS.size()-1))%HITS.size()
		var pan:=clampf((impact.z-1160.)/1570.,-.4,.4)
		layer(track,HITS[last],impact.x*duration,level*impact.y,pan)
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
