extends SceneTree
const Bot=preload("res://tools/strategy.gd")

func _initialize()->void:
	var bot:=Bot.new()
	bot.chapter_trial=true
	var results:={}
	for rid in [0,63,64,65]:
		bot.desired_path=rid
		var data:={"runs":1000,"offered":0,"bought":0,"activated":0,"boss":0,"cleared":0,"winning_attacks":0}
		for seed_id in data.runs:
			var state:=bot.play(seed_id,7)
			if not state:quit(1);return
			data.offered+=int(bot.trial_offer)
			data.bought+=int(state.stats.path_relic!=0)
			data.activated+=int(bot.trial_uses>0)
			data.boss+=int(state.stats.bosses>0)
			if state.stage==6:
				data.cleared+=1
				data.winning_attacks+=bot.trial_turns
		results[str(rid)]=data
		print(rid," ",data)
	var file:=FileAccess.open("res://docs/v14_paths.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(results,"  "))
	file.close()
	quit()
