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
			elif n.playing:n.volume_db=linear_to_db(gain)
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
const COINS=[preload("res://assets/sfx/buy.wav"),preload("res://assets/sfx/buy2.wav"),preload("res://assets/sfx/buy3.wav")]
var foley:=Foley.new()
var coin:=-1
var voices:Array[AudioStreamPlayer]=[]
var cursor:=0
var current_throw:AudioStreamPlayer

func voice(stream:AudioStream,pitch:float)->AudioStreamPlayer:
	if voices.size()<6:
		var player:=AudioStreamPlayer.new()
		voices.append(player)
		add_child(player)
	var n:=voices[cursor]
	cursor=(cursor+1)%6
	if n==current_throw:current_throw=null
	n.stream=stream
	n.volume_db=linear_to_db(prefs.sound*prefs.master*.000085)
	n.pitch_scale=pitch
	n.play()
	return n

func quiet()->bool:
	return DisplayServer.get_name()=="headless" or not prefs.sound or not prefs.master

func roll(contacts:Array[Vector4],seconds:float)->void:
	if quiet():return
	current_throw=voice(foley.mix(contacts,seconds),1.)

func skip_throw()->void:
	if current_throw and current_throw.playing:
		var n:=current_throw
		var fade:=create_tween()
		fade.tween_property(n,"volume_db",-70.,.016)
		fade.tween_callback(n.stop)
	current_throw=null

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
