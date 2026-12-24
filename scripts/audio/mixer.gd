extends Node
const AUDIO:="res://assets/block/audio/"
const MUSIC_BUS:=&"BR Music"
const AMBIENT_BUS:=&"BR Street"
const FX_BUS:=&"BR Effects"
var music:=AudioStreamPlayer.new()
var street:=AudioStreamPlayer.new()
var district:=-1
var stop_tween:Tween
var prefs:Dictionary
var effects_gain:=-1.

func _ready() -> void:
	for bus in [MUSIC_BUS,AMBIENT_BUS,FX_BUS]:
		if AudioServer.get_bus_index(bus)<0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count-1,bus)
	add_child(music)
	add_child(street)
	music.bus=MUSIC_BUS
	street.bus=AMBIENT_BUS

func loop(player:AudioStreamPlayer,file:String)->void:
	var stream:AudioStreamOggVorbis=load(AUDIO+file+".ogg")
	stream.loop=true
	player.stream=stream
	player.play()

func apply(settings:Dictionary,_game:bool) -> void:
	prefs=settings
	var gain:float=prefs.sound*prefs.master*.000085
	if gain!=effects_gain:
		effects_gain=gain
		for n in voices:
			if not gain:n.stop()
			elif n.playing:n.volume_db=linear_to_db(gain*float(n.get_meta("gain",1.)))
	street.volume_linear=gain*.24
	street.stream_paused=not gain
	music.volume_linear=prefs.music*prefs.master*.000032
	if not music.stream and prefs.music and prefs.master and DisplayServer.get_name()!="headless":
		loop(music,"sidewalk")
	if not prefs.music or not prefs.master:music.stream_paused=true
	elif not stop_tween or not stop_tween.is_valid():music.stream_paused=false

func place(index:int)->void:
	if quiet() or district==index:return
	district=clampi(index,0,7)
	loop(street,"street"+str(district))

func _exit_tree() -> void:
	for player in [music,street]:
		player.stream_paused=false
		player.stop()
		player.stream=null

const Foley=preload("res://scripts/audio/foley.gd")
const Cues=preload("res://scripts/audio/cues24.gd")
var cues:=Cues.new()
const COINS=[preload("res://assets/sfx/buy.wav"),preload("res://assets/sfx/buy2.wav"),preload("res://assets/sfx/buy3.wav")]
var foley:=Foley.new()
var coin:=-1
var voices:Array[AudioStreamPlayer]=[]
var cursor:=0
var current_throw:AudioStreamPlayer
var scatter:AudioStreamPlayer

func voice(stream:AudioStream,pitch:float,gain:float=1.,score:bool=false)->AudioStreamPlayer:
	if voices.size()<6:
		var player:=AudioStreamPlayer.new()
		player.bus=FX_BUS
		voices.append(player)
		add_child(player)
	var n:=voices[cursor]
	cursor=(cursor+1)%6
	if n==current_throw:current_throw=null
	if n==scatter:scatter=null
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
	if seconds>.3 and contacts.size()>6:
		scatter=voice(load(AUDIO+"grit.ogg"),foley.rng.randf_range(1.05,1.24),.4)
	current_throw=voice(foley.mix(contacts,seconds),1.)

func skip_throw()->void:
	if current_throw:fade_voice(current_throw)
	current_throw=null
	if scatter:fade_voice(scatter)
	scatter=null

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
		voice(COINS[coin],foley.rng.randf_range(.966,1.015),.55)
		voice(load(AUDIO+"paper.ogg"),foley.rng.randf_range(.94,1.05),.78)
		voice(load(AUDIO+"register.ogg"),.89,.60)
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

func marker()->void:
	if not quiet():voice(load(AUDIO+"pick.wav"),foley.rng.randf_range(.96,1.02),.52)

func collect()->void:
	if not quiet():voice(load(AUDIO+"collect.wav"),1.,.66)

func crowd()->void:
	if not quiet():voice(load(AUDIO+"crowd.ogg"),foley.rng.randf_range(.93,1.03),.78)

func vinyl(react:bool)->void:
	if not quiet():
		voice(load(AUDIO+"stop.ogg"),1.)
		if react:voice(load(AUDIO+"groan.ogg"),.96,.79)
	if not music.playing:return
	# Duck the track independently of the volume sliders, even during a settings change.
	if stop_tween and stop_tween.is_valid():stop_tween.kill()
	stop_tween=create_tween()
	stop_tween.tween_property(music,"pitch_scale",.22,.16).from(1.)
	stop_tween.tween_callback(func():music.stream_paused=true)
	stop_tween.tween_interval(.34)
	stop_tween.tween_callback(func():
		music.pitch_scale=1.
		music.stream_paused=not prefs.music or not prefs.master)
