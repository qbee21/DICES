extends SceneTree
const Bot=preload("res://tools/strategy.gd")
func _initialize() -> void:
	var args:=OS.get_cmdline_user_args()
	var count:=int(args[0]) if args.size() else 1250
	var bot:=Bot.new()
	bot.order_trial="orders" in args
	bot.secret_trial="secret" in args
	var path:="res://docs/"+(args[1] if args.size()>1 else "simulation")+".json"
	var results:={}
	var styles:=range(8)
	if args.size()>2:styles=[int(args[2])]
	for j in styles:
		var rec:={"events":0,"secrets":0,"rivals":0,"upgrades":0,"trophies":{},"triggers":{},"bosses":0,"elites":0,"caches":0,"runs":count,"wins":0,"stage":0,"rolls":0,"busts":0,"buys":0,"chips":0,"income":0,"deaths":{},"relics":{},"mods":{},"winners":[]}
		bot.metrics={"visits":0,"skips":0,"partners":0,"offered":{},"activated":{},"sets":{},"banks":0,"hot":0,"hands":[0,0,0,0,0,0,0,0,0],"equipped":{}}
		rec.metrics=bot.metrics
		for i in count:
			var s:=bot.play(i,j)
			if not s:
				quit(1)
				return
			if bot.secret_trial:
				for depth in s.stats.hidden:
					var art:String=s.stats.hidden[depth]
					rec.metrics[art]=rec.metrics.get(art,0)+1
					if s.stage>depth or s.phase=="victory":rec.metrics[art+"_wins"]=rec.metrics.get(art+"_wins",0)+1
			if bot.order_trial:rec.metrics.orders=rec.metrics.get("orders",0)+s.stats.orders
			for k in ["phases","hex_hits"]:rec.metrics[k]=rec.metrics.get(k,0)+s.stats[k]
			for k in s.stats.counters:rec.metrics[k]=rec.metrics.get(k,0)+s.stats.counters[k]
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
