extends Node
var music:=AudioStreamPlayer.new()
var prefs:Dictionary
var track:=""
var effects_gain:=-1.
func _ready() -> void:
	add_child(music)
func apply(settings:Dictionary,game:bool) -> void:
	prefs=settings
	var gain:float=prefs.sound*prefs.master*.000085
	if gain!=effects_gain:
		effects_gain=gain
		for n in voices:
			if not gain:n.stop()
			elif n.playing:n.volume_db=linear_to_db(gain*float(n.get_meta("gain",1.)))
	if DisplayServer.get_name()=="headless":return
	var name:="1007" if game else "846"
	music.volume_db=linear_to_db(maxf(0.00001,prefs.music*prefs.master*0.000055))
	if name!=track:
		track=name
		var sound:AudioStreamWAV=load("res://assets/music/"+name+".wav")
		sound.loop_mode=AudioStreamWAV.LOOP_FORWARD
		sound.loop_end=int(sound.data.size()/2.0)
		music.stream=sound
		music.play()
	music.stream_paused=not prefs.music or not prefs.master

func _exit_tree() -> void:
	music.stop()
	music.stream=null

const Foley=preload("res://scripts/audio/foley.gd")
const Cues=preload("res://scripts/audio/cues24.gd")
var cues:=Cues.new()
const COINS=[preload("res://assets/sfx/buy.wav"),preload("res://assets/sfx/buy2.wav"),preload("res://assets/sfx/buy3.wav")]
var foley:=Foley.new()
var coin:=-1
var voices:Array[AudioStreamPlayer]=[]
var cursor:=0
var current_throw:AudioStreamPlayer

func voice(stream:AudioStream,pitch:float,gain:float=1.,score:bool=false)->AudioStreamPlayer:
	if voices.size()<6:
		var player:=AudioStreamPlayer.new()
		voices.append(player)
		add_child(player)
	var n:=voices[cursor]
	cursor=(cursor+1)%6
	if n==current_throw:current_throw=null
	if n.has_meta("fade"):
		var fade:Tween=n.get_meta("fade")
		if fade.is_valid():fade.kill()
		n.remove_meta("fade")
	n.set_meta("gain",gain)
	n.set_meta("score",score)
	n.stream=stream
	n.volume_db=linear_to_db(prefs.sound*prefs.master*.000085*gain)
	n.pitch_scale=pitch
	n.play()
	return n

func quiet()->bool:
	return DisplayServer.get_name()=="headless" or not prefs.sound or not prefs.master

func roll(contacts:Array[Vector4],seconds:float)->void:
	if quiet():return
	current_throw=voice(foley.mix(contacts,seconds),1.)

func skip_throw()->void:
	if current_throw:fade_voice(current_throw)
	current_throw=null

func fade_voice(n:AudioStreamPlayer)->void:
	if not n.playing or n.has_meta("fade"):return
	var fade:=create_tween()
	n.set_meta("fade",fade)
	fade.tween_property(n,"volume_db",-70.,.016)
	fade.tween_callback(n.stop)

func skip_score24()->void:
	for n in voices:
		if n.get_meta("score",false):fade_voice(n)

func cue24(kind:String,step:int=0,strength:float=.5)->AudioStreamPlayer:
	if quiet():return null
	var sample:=cues.clip(kind)
	if sample==null:return null
	var power:=clampf(strength,0.,1.)
	var gain:=lerpf(.53,.96,power)
	return voice(sample,Cues.pitch(kind,step,power),gain,kind in ["combo","relic","charge"])

func play(key:String)->void:
	if quiet():return
	if key=="buy":
		coin=(coin+foley.rng.randi_range(1,2))%3
		voice(COINS[coin],foley.rng.randf_range(.966,1.015))
	else:
		voice(load("res://assets/sfx/"+key+".wav"),foley.rng.randf_range(.92,1.08))

func impact(heavy:bool,shield:bool,break_kind:int=-1)->void:
	if quiet():return
	var sound_kind:=Foley.Contact.SHIELD if shield else (Foley.Contact.HEAVY if heavy else Foley.Contact.HIT)
	voice(foley.contact(sound_kind),1.)
	if break_kind>=0:voice(foley.fracture(break_kind),1.)

func reveal(step:int)->AudioStreamPlayer:
	if quiet():return null
	return voice(foley.reveal(),[1.,1.12246,1.25992,1.49831][mini(step,3)])
