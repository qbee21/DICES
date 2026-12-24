extends SceneTree

const Run=preload("res://scripts/core/run.gd")
const Forecast=preload("res://scripts/core/forecast26.gd")
const Overlay=preload("res://scripts/ui/forecast26.gd")
var checks:=0
var bad:=0

func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:
		bad+=1
		print("FAIL ",msg)

func game(held:int,ids:Array=[])->Run:
	var r:=Run.new("SIM0")
	r.s.active=ids
	r.start(0)
	r.roll(false,[1,1,2,2,2])
	r.s.held=held
	return r

func finish(r:Run,wager:bool=false)->Forecast:
	var snapshot:=r.s.duplicate(true)
	var hand:=r.preview.duplicate(true)
	var f:=Forecast.new(r,wager)
	check(not f.step(0) and f.done==1,"one trial per zero-budget step")
	while not f.step():pass
	check(snapshot==r.s and hand==r.preview,"no mutation of state, RNG, preview or modifiers")
	if f.odds and f.exact:
		check(f.odds.outcomes==f.count and f.odds.misses==f.busts,"identical to exact odds")
	return f

func exact_trials()->bool:
	var r:=game(15)
	var f:=finish(r)
	check(f.exact and f.count==6 and f.busts==2 and f.improved==2 and f.kills==2,"ordinary six outcomes")
	check(f.current==558. and f.removed==200.,"separate overkill and effective damage")
	check(r.can_all_in(),"wager is legal on this hand")
	var w:=finish(r,true)
	var busts:=0
	var kills:=0
	var gains:=0
	for k in 6:
		var probe:=Run.new("",0,r.s.duplicate(true))
		check(probe.all_in(false,[1,1,2,2,k]),"wager accepted")
		if probe.last.event=="bust":
			busts+=1
		else:
			kills+=int(probe.last.attack.hp.max()<=0.)
			gains+=int(probe.last.attack.net>w.current)
	check(w.current==f.current and w.kills==4 and w.kills==kills and w.improved==gains and w.busts==busts,"all in uses the real strike")
	var j:=game(7,[53])
	var fresh:=finish(j)
	check(fresh.count==72 and fresh.busts==0 and fresh.improved==24,"both Joker slots weighted equally")
	j.s.rerolls26=2
	var spent:=finish(j)
	check(spent.count==36 and spent.busts==2,"expired Joker")
	var protected:=game(15)
	protected.s.dice[0].etch.fill(11)
	protected.s.bolts=2
	protected.s.bank=100.
	protected.s.fight.hp=[100.]
	protected.recalc()
	var cursed:=finish(protected)
	check(cursed.loss==30 and cursed.current==protected.forecast().net,"third bolt and curse")
	r.s.rerolls26=8
	check(Forecast.new(r).count==0,"no speculative rolls at heat limit")
	return true

func samples()->bool:
	var r:=game(1,[53])
	var f:=finish(r)
	check(not f.exact and f.count==Forecast.SAMPLES and f.odds.outcomes==5184,"sampled damage, exact bust")
	var copy:=Run.new("",0,r.s.duplicate(true))
	copy.s.streams=Run.D.streams("DIFFERENT")
	var other:=finish(copy)
	check([f.busts,f.improved,f.kills]==[other.busts,other.improved,other.kills],"no knowledge of future rolls")
	var hot:=finish(game(0))
	check(hot.hot and not hot.exact and hot.count==Forecast.SAMPLES and hot.kills==hot.count,"Hot Dice includes temporary points")
	var r2:=game(15)
	r2.s.locked=15
	r2.s.risk=3
	var risk:=finish(r2)
	check(risk.busts==4 and risk.kills==2,"maximum risk")
	return true

func frozen_rolls()->bool:
	var r:=Run.new("FROST")
	r.s.stage=10
	check(r.start(0) and r.roll(false,[1,1,2,3,5]) and r.bank(),"trigger boss freeze")
	var slot:int=r.s.fight.marked
	check(r.roll(false,[1,1,1,1,1]) and r.iced(slot),"next hand is frozen")
	var regular:=finish(r)
	check(not regular.hot and regular.odds.outcomes==1296,"four dice in reroll forecast")
	for i in 5:
		if i!=slot:check(r.toggle(i),"hold remaining dice")
	var hot:=finish(r)
	check(hot.hot and hot.count==Forecast.SAMPLES,"hot forecast with frozen die")
	var repeated:=finish(r)
	check([hot.busts,hot.improved,hot.kills]==[repeated.busts,repeated.improved,repeated.kills],"repeatable hot forecast")
	return true

func overlay()->bool:
	var ui=load("res://scripts/ui/canvas.gd").new()
	ui.layer=Control.new()
	ui.add_child(ui.layer)
	ui.r=game(15)
	ui.s=ui.r.s
	Overlay.mount(ui)
	var v=ui.layer.get_node("Forecast26")
	check(not v.visible and not v.forecast,"no simulation while hidden")
	var key:=InputEventKey.new()
	key.keycode=KEY_SHIFT
	key.pressed=true
	v._input(key)
	for i in 6:v._process(0.)
	check(v.visible and v.numbers[1].text=="33,3%" and v.numbers[3].text=="33,3%","RU hold to view")
	key.pressed=false
	v._input(key)
	v._process(0.)
	check(not v.visible,"release to dismiss")
	v.free()
	ui.prefs.lang=1
	Overlay.mount(ui,true)
	v=ui.layer.get_node("Forecast26")
	for i in 6:v._process(0.)
	check(v.visible and v.numbers[1].text=="33.3%" and v.numbers[3].text=="66.7%","EN wager is visible without Shift")
	ui.free()
	return true

func _initialize()->void:
	if "--qa" not in OS.get_cmdline_user_args():quit(1);return
	for test in [exact_trials,samples,frozen_rolls,overlay]:
		check(test.call()==true,"test completed")
	print("Forecast26 ",checks," checks, ",bad," failures")
	quit(int(bad>0))
