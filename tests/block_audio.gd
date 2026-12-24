extends SceneTree

const Talk=preload("res://scripts/ui/reactions_block.gd")
const Run=preload("res://scripts/core/run.gd")

class Board:
	extends "res://scripts/ui/canvas.gd"
	var skip_animation:=false
	func duration()->float:
		return 0. if prefs.reduced else .42

class Mixer:
	extends "res://scripts/audio/mixer.gd"
	func quiet()->bool:
		return not prefs.sound or not prefs.master

var checks:=0
var bad:=0

func verify(ok:bool,msg:String)->void:
	checks+=1
	if not ok:
		print("FAIL ",msg)
		bad+=1

func captions(layer:Control)->String:
	var text:=""
	for node in layer.get_children():
		for child in node.get_children():
			if child is Label:text+=child.text+" "
	return text

func clear(layer:Control)->void:
	for child in layer.get_children():child.free()

func _initialize()->void:
	if "--qa" not in OS.get_cmdline_user_args():quit(1);return
	await process_frame
	var ui:=Board.new()
	root.add_child(ui)
	ui.page="round"
	ui.layer=Control.new()
	ui.add_child(ui.layer)
	var mixer:=Mixer.new()
	ui.add_child(mixer)
	ui.sounds=mixer
	var talk:=Talk.new()
	var ru:={}
	var en:={}
	for event in talk.lines:
		for line in talk.lines[event]:
			verify(int(line[0]) in range(8),"speaker")
			verify(not line[1].is_empty() and not line[2].is_empty() and not ru.has(line[1]) and not en.has(line[2]),"translations")
			ru[line[1]]=1
			en[line[2]]=1
		var prev:=[]
		for i in 12:
			var row:=talk.pick(event)
			verify(row not in prev,"recent "+event)
			prev.append(row)
			if prev.size()>2:prev.pop_front()
	verify(ru.size()>=60,"reaction count")
	mixer.apply(ui.prefs,false)
	for bus in [mixer.MUSIC_BUS,mixer.AMBIENT_BUS,mixer.FX_BUS]:
		verify(AudioServer.get_bus_index(bus)>0,"bus "+bus)
	mixer.loop(mixer.music,"sidewalk")
	verify(mixer.music.stream.loop and mixer.music.stream.get_length()>60,"score")
	for i in 8:
		mixer.place(i)
		verify(mixer.street.stream.loop and mixer.street.stream.get_length()>20,"street "+str(i))
		var stream:=mixer.street.stream
		mixer.place(i)
		verify(stream==mixer.street.stream,"keep playing")
	for sample in ["paper","register","grit","groan","stop","crowd"]:
		var clip:AudioStream=load(mixer.AUDIO+sample+".ogg")
		verify(clip.get_length()>.1 and clip.get_length()<2 and not clip.loop,"one shot "+sample)
	for cue in ["pick","collect"]:
		var slot:=mixer.cursor
		if cue=="pick":mixer.marker()
		else:mixer.collect()
		var effect:=mixer.voices[slot]
		verify(effect.stream.resource_path.ends_with(cue+".wav") and effect.stream.get_length()<.7 and effect.get_meta("gain")<.7,"soft "+cue)
	mixer.play("buy")
	mixer.crowd()
	ui.r=Run.new("BLOCK_AUDIO")
	ui.s=ui.r.s
	verify(ui.r.start(0),"start")
	verify(ui.r.roll(false,[0,0,0,0,0]),"roll")
	var snapshot:=ui.s.duplicate(true)
	var note:=talk.before(ui,"hot")
	talk.after(ui,note)
	verify(snapshot==ui.s,"preview and reaction never touch gameplay")
	verify(ui.layer.get_child_count()==1,"rare")
	verify(ui.layer.get_child(0).mouse_filter==Control.MOUSE_FILTER_IGNORE,"pass through")
	talk.broke(ui)
	verify(ui.layer.get_child_count()==1,"cooldown")
	clear(ui.layer)
	ui.prefs.reduced=true
	ui.prefs.reactions=false
	talk.broke(ui)
	verify(ui.layer.get_child_count()==0 and talk.outcome(ui,true)=="","disabled")
	ui.r.last={"event":"bust"}
	ui.s.bolts=1
	talk.after(ui,{"bolts":0,"bank":0.})
	verify("1/3" in captions(ui.layer),"first")
	clear(ui.layer)
	ui.s.bolts=2
	talk.after(ui,{"bolts":1,"bank":0.})
	verify("2/3" in captions(ui.layer),"warning")
	clear(ui.layer)
	ui.s.bank=700.
	ui.s.bolts=0
	note={"bolts":2,"bank":1000.}
	talk.after(ui,note)
	verify("−300" in captions(ui.layer) and "BRUH!" not in captions(ui.layer),"penalty when muted")
	clear(ui.layer)
	ui.prefs.reactions=true
	ui.prefs.lang=1
	talk.next_line=-1
	talk.after(ui,note)
	verify("−300" in captions(ui.layer) and "BRUH!" in captions(ui.layer),"penalty")
	clear(ui.layer)
	ui.r.last={"event":"bank","attack":{"loss":35.}}
	talk.after(ui,note)
	verify("−35" in captions(ui.layer),"bank curse loss")
	clear(ui.layer)
	talk.next_line=-1
	talk.purchase(ui,9)
	verify("BIG MONEY!" in captions(ui.layer) and "−9" in captions(ui.layer),"expensive")
	verify(talk.outcome(ui,true)==talk.outcome(ui,true) and talk.outcome(ui,true)!=talk.outcome(ui,false),"stable outcome")
	ui.s.bank=Run.P.mul(ui.s.target,.95)
	talk.outcome(ui,false)
	verify(talk.ending_key=="close","near miss")
	ui.s.bank=0.
	ui.r.last={"event":"bust"}
	talk.outcome(ui,false)
	verify(talk.ending_key=="bust_out","final bolt")
	ui.s.stats.busts=0
	talk.outcome(ui,true)
	verify(talk.ending_key=="clean","perfect win")
	ui.prefs.master=0
	mixer.apply(ui.prefs,false)
	verify(mixer.music.stream_paused and mixer.street.stream_paused,"master mute")
	var cursor:=mixer.cursor
	mixer.crowd()
	mixer.marker()
	mixer.collect()
	mixer.vinyl(true)
	verify(mixer.cursor==cursor,"no sound on mute")
	ui.free()
	OS.delay_msec(85)
	await process_frame
	await process_frame
	print("block_audio ",checks," checks, ",bad," failures")
	quit(int(bad>0))
