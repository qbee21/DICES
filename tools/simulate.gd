extends SceneTree
const Bot=preload("res://tools/strategy.gd")
func _initialize() -> void:
	var args:=OS.get_cmdline_user_args()
	var qa:=args.find("--qa")
	if qa>=0:args.remove_at(qa)
	var count:=int(args[0]) if args.size() else 1250
	if count<=0:
		push_error("Run count must be positive")
		quit(1)
		return
	var bot:=Bot.new()
	for arg in args:
		if arg.begins_with("ascent="):
			var level:=int(arg.get_slice("=",1))
			if level<1 or level>Bot.Run.D.ASCENT_LEVELS:
				push_error("ascent must be 1–5")
				quit(1)
				return
			bot.difficulty=Bot.Run.D.FIRST_ASCENT+level-1
	bot.material_policy=1 if "stack" in args else (-1 if "mix" in args else 0)
	if "neutral" in args:Bot.Run.D.balance.resonance.fill(1.)
	bot.abilities19="abilities19" in args
	bot.shop19="shop19" in args
	bot.powers19="powers19" in args or bot.shop19
	bot.order_trial="orders" in args
	bot.secret_trial="secret" in args
	var path:="res://docs/"+(args[1] if args.size()>1 else "simulation")+".json"
	var results:={}
	var styles:=range(8)
	if args.size()>2:styles=[int(args[2])]
	for j in styles:
		var rec:={"events":0,"secrets":0,"rivals":0,"upgrades":0,"trophies":{},"triggers":{},"bosses":0,"elites":0,"caches":0,"runs":count,"difficulty":bot.difficulty,"wins":0,"stage":0,"rolls":0,"busts":0,"buys":0,"chips":0,"income":0,"deaths":{},"relics":{},"mods":{},"winners":[]}
		bot.metrics={"visits":0,"skips":0,"partners":0,"offered":{},"activated":{},"sets":{},"banks":0,"hot":0,"hands":[0,0,0,0,0,0,0,0,0],"equipped":{}}
		bot.metrics.resonance={"runs":0,"banks":0,"tiers":{},"families":{},"first":{}}
		rec.metrics=bot.metrics
		for i in count:
			var s:=bot.play(i,j)
			if not s:
				quit(1)
				return
			if bot.material_policy:
				var study:Dictionary=rec.metrics.resonance
				if not study.has("largest"):
					study.largest={}
					study.policy=bot.material_policy
					study.neutral="neutral" in args
				var counts:=[0,0,0,0,0,0]
				for die in s.dice:
					var group:=Bot.Run.S.family(die.trait_id)
					if group:counts[group]+=1
				var size:int=counts.max()
				study.largest[size]=study.largest.get(size,0)+1
			if bot.secret_trial:
				for depth in s.stats.hidden:
					var art:String=s.stats.hidden[depth]
					rec.metrics[art]=rec.metrics.get(art,0)+1
					if s.stage>depth or s.phase=="victory":rec.metrics[art+"_wins"]=rec.metrics.get(art+"_wins",0)+1
			if bot.order_trial:rec.metrics.orders=rec.metrics.get("orders",0)+s.stats.orders
			for k in ["phases","hex_hits"]:rec.metrics[k]=rec.metrics.get(k,0)+s.stats.get(k,0)
			for k in s.stats.counters:rec.metrics[k]=rec.metrics.get(k,0)+s.stats.counters[k]
			for k in ["skills19","tiers19"]:
				if not rec.metrics.has(k):rec.metrics[k]=[0,0,0,0,0,0]
				for idx in 6:rec.metrics[k][idx]+=s.stats[k][idx]
			if bot.shop19:rec.metrics.visits19=rec.metrics.get("visits19",0)+s.stats.get("visits19",0)
			rec.metrics.forged19=rec.metrics.get("forged19",0)+s.stats.forged19
			rec.metrics.hot+=s.stats.hot
			for h in 9:rec.metrics.hands[h]+=s.stats.hands[h]
			for rid in s.stats.used:bot.measure("equipped",rid)
			for key in ["events","secrets","upgrades"]:rec[key]+=s.stats[key]
			rec.rivals+=s.stats.rivals.size()
			for rid in s.stats.trophies:
				rec.trophies[rid]=rec.trophies.get(rid,0)+1
				if s.stats.trophy_hits.get(rid,0)>0:rec.triggers[rid]=rec.triggers.get(rid,0)+1
			for key in ["bosses","elites","caches"]:rec[key]+=s.stats[key]
			rec.stage+=s.stage
			rec.chips+=s.chips
			rec.income+=s.stats.earned
			for key in ["busts","rolls","buys"]: rec[key]+=s.stats[key]
			if s.phase=="victory":
				rec.wins+=1
				rec.winners.append([i,s.active,s.stats.mods])
			else: rec.deaths[s.stage]=rec.deaths.get(s.stage,0)+1
			for id in s.owned: rec.relics[id]=rec.relics.get(id,0)+1
			for id in s.stats.mods: rec.mods[id]=rec.mods.get(id,0)+1
		for key in ["stage","rolls","busts","buys","chips","income"]: rec[key]=snappedf(float(rec[key])/count,0.001)
		results[bot.names[j]]=rec
		print(bot.names[j]," wins=",rec.wins," stage=",rec.stage," deaths=",rec.deaths)
		var file:=FileAccess.open(path,FileAccess.WRITE)
		file.store_string(JSON.stringify(results,"  "))
		file.close()
	quit()
