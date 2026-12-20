extends SceneTree
# Baseline runs measure power on entry, then keep the original targets.
# Pass "adaptive" to compare the same strategies and seeds with scaling on.
const Bot=preload("res://tools/strategy.gd")
var adaptive:=false
var samples:Dictionary={}

func observe(s:Dictionary)->void:
	if s.stage==1:return
	if not samples.has(s.stage):samples[s.stage]=[]
	samples[s.stage].append(s.adaptation.power)
	if not adaptive:s.adaptation.factor=1.

func _initialize()->void:
	var args:=OS.get_cmdline_user_args()
	var count:=int(args[0]) if args.size() else 48
	var first:=0
	for arg in args:
		if arg.begins_with("start="):first=int(arg.trim_prefix("start="))
	adaptive="adaptive" in args
	var bot:=Bot.new()
	bot.shop19=true
	bot.powers19=true
	bot.on_map=observe
	var wins:=0
	var styles:=range(bot.names.size())
	if args.size()>1 and args[1].is_valid_int():styles=[int(args[1])]
	for style in styles:
		for i in count:
			var state:=bot.play(first+i,style)
			if not state:quit(1);return
			wins+=int(state.phase=="victory")
	print("Wins ",wins," / ",count*styles.size())
	for stage in samples:
		var row:Array=samples[stage]
		row.sort()
		print(stage," n=",row.size()," median=",row[ceili(.5*row.size())-1])
	if "raw" in args:print(JSON.stringify(samples))
	quit()
