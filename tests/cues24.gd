extends SceneTree

const Cues=preload("res://scripts/audio/cues24.gd")

class TestMixer:
	extends "res://scripts/audio/mixer.gd"
	# Allow playback on the headless Dummy driver.
	func quiet()->bool:
		return not prefs.sound or not prefs.master

var checks:=0
var bad:=0

func verify(ok:bool,msg:String)->void:
	checks+=1
	if not ok:
		print("FAIL ",msg)
		bad+=1

func _initialize()->void:
	if "--qa" not in OS.get_cmdline_user_args():quit(1);return
	await process_frame
	var bank:=Cues.new()
	for kind in Cues.LENGTHS:
		var clip:=bank.clip(kind)
		var pcm:=clip.data
		verify(clip==bank.clip(kind),"cache "+kind)
		verify(pcm.decode_s16(0)==0 and pcm.decode_s16(pcm.size()-2)==0,"clean edges "+kind)
		var peak:=0
		for i in range(0,pcm.size(),2):
			peak=maxi(peak,absi(pcm.decode_s16(i)))
		verify(peak>2400 and peak<=10600,"headroom "+kind)
	for step in range(1,8):
		verify(Cues.pitch("relic",step,.5)>Cues.pitch("relic",step-1,.5),"ascending relic")
	var mixer:=TestMixer.new()
	root.add_child(mixer)
	mixer.apply({"master":100,"sound":100,"music":0},false)
	var first:=mixer.cue24("combo")
	var quiet:=mixer.cue24("relic",0,0.)
	var loud:=mixer.cue24("relic",1,1.)
	var impact:=mixer.cue24("slam")
	verify(quiet.volume_db<loud.volume_db,"strength")
	mixer.apply({"master":50,"sound":100,"music":0},false)
	verify(quiet.volume_db<loud.volume_db,"retain levels")
	mixer.skip_score24()
	verify(first.has_meta("fade") and not impact.has_meta("fade"),"skip leaves impact intact")
	for i in 3:mixer.cue24("boss")
	verify(mixer.voices.size()==6 and not first.has_meta("fade"),"reuse cancels pending fade")
	mixer.apply({"master":0,"sound":100,"music":0},false)
	verify(mixer.cue24("boss")==null and not first.playing,"master mute")
	mixer.apply({"master":100,"sound":0,"music":0},false)
	verify(mixer.cue24("boss")==null,"effects mute")
	mixer.queue_free()
	# Let the Dummy driver drain its stopped playbacks before engine teardown.
	OS.delay_msec(85)
	await process_frame
	await process_frame
	print("cues24 ",checks," checks, ",bad," failures")
	quit(1 if bad else 0)
