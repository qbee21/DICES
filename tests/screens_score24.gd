extends "res://tests/screens15.gd"

const Tally=preload("res://scripts/ui/tally24.gd")
const Passage=preload("res://scripts/ui/passage23.gd")

func passage(kind:String)->bool:
	return ui.layer.get_children().any(func(n):return n is Passage and n.kind==kind)

func pair_game()->Run:
	var run:=game(5,"boss",[1,2,7,6,13])
	run.s.rule=0
	run.s.muted=0
	run.s.owned=run.s.active.duplicate()
	run.roll(false,[1,2,1,2,5])
	return run

func _initialize()->void:
	if "--qa" not in OS.get_cmdline_user_args():quit(1);return
	await process_frame
	ui=load("res://scenes/main.tscn").instantiate()
	root.add_child(ui)
	Save.prefix="user://qa24_score_"
	ui.prefs.merge({"lang":0,"sound":0,"music":0,"speed":3,"scale":1.,"reduced":false,"tray3d":true,"particles":true,"flash":true},true)
	ui.toss.rng.seed=177
	verify(Tally.triggers([["r2",0,30],["r2",1,5],["m7",2,3],["r3",2,1],["r4",0,0]])==["r2"],"one pulse per effective relic")
	for skip in [true,false]:
		var run:=pair_game()
		ui.launch(run)
		var expected:=run.forecast()
		ui.land(.42)
		await create_timer(.24).timeout
		var reveal=ui.layer.get_node("HandReveal")
		verify(reveal.card.mask==15 and reveal.card.title=="ДВЕ ПАРЫ","exactly one hand on the roll")
		if not skip:await snap("pairs24")
		ui.last_action=-1000
		ui.dispatch("bank")
		var after:=run.s.duplicate(true)
		var tally=ui.layer.get_node("Tally")
		var clash=ui.layer.get_node("Clash")
		verify(tally.mask==15 and tally.points.size()==4 and tally.amount==expected.damage,"only the four scoring dice")
		verify(tally.relics==["r1","r2","r7","r13"],"pair-only bonus omitted")
		verify(find_strike().from_points.size()==4,"four strike sources")
		verify(tally.lead>0. and not clash.touched,"wind-up")
		ui.dispatch("bank")
		if skip:
			await key(KEY_TAB)
		else:
			await create_timer(.37).timeout
			verify(tally.progress>0. and tally.progress<1. and not clash.touched,"counter before contact")
			await snap("charge24")
			while ui.busy and not clash.touched:await process_frame
			verify(ui.busy and tally.counter.text.ends_with(ui.form(expected.damage)),"actual damage at contact")
			await snap("hit24")
		while ui.busy:await process_frame
		verify(run.s==after and run.s.banks==1 and run.s.stats.hands[3]==1,"one settlement")
		verify(not ui.layer.has_node("Tally"),"clean redraw")
		if skip:verify(not passage("reward"),"skip suppresses extra fanfare")
	ui.prefs.merge({"tray3d":false,"lang":1,"scale":1.15,"speed":0},true)
	var smith:=Run.new("TEMPER")
	Run.Rooms.enter(smith.s,"grandforge")
	ui.launch(smith)
	ui.dispatch("action",0)
	verify(smith.s.event.done and passage("smith"),"hammer on successful change")
	ui.launch(game(3,"cache"))
	var card:int=ui.s.goods[0].id
	ui.dispatch("claim",0)
	verify(card in ui.s.owned and passage("buy"),"treasure flies to inventory")
	ui.prefs.reduced=true
	ui.launch(pair_game())
	ui.last_action=-1000
	ui.dispatch("bank")
	verify(not ui.busy and not ui.layer.has_node("Tally") and not passage("reward"),"reduced motion is immediate")
	ui.queue_free()
	await process_frame
	print("screens_score24 ",checks," checks, ",bad," failures")
	quit(1 if bad else 0)
