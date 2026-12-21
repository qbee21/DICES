extends SceneTree
const Run=preload("res://scripts/core/run.gd")
const Heat=Run.Heat
const Save=preload("res://scripts/core/storage.gd")
const PAIRS=[1,1,2,2,5]
const ONES=[0,0,0,0,0]
var good:=0
var bad:=0

func expect(ok:bool,what:String)->void:
	if ok:good+=1
	else:
		print("FAIL ",what)
		bad+=1

func game(ids:Array=[],key:String="SIM0")->Run:
	var r:=Run.new(key)
	r.s.active=ids
	r.start(0)
	r.s.target=1.e10
	r.s.fight.hp=[r.s.target]
	r.s.fight.maxhp=[r.s.target]
	return r

func old_loop()->void:
	for n in 32:
		var r:=game([53],"LOOP"+str(n))
		r.roll(false,PAIRS)
		for j in 4:r.toggle(j)
		for i in 2:
			expect(Run.Risk.odds(r.s,r.next_risk()).misses==0,"joker active")
			expect(not r.can_all_in(),"no free wager")
			expect(r.roll(false,PAIRS) and r.choosing() and r.s.joker==4,"joker guarantees house")
		expect(Run.Risk.odds(r.s,r.next_risk()).misses==4,"four misses of six after joker")
		expect(r.roll(false,PAIRS) and r.last.event=="bust" and r.s.tries==2,"no infinite house")
		expect(not Heat.value(r.s) and r.roll(false,PAIRS) and r.s.joker>=0,"fresh attempt")
	for safe in [false,true]:
		var r:=game()
		if safe:
			for d in r.s.dice:d.faces.fill(1)
		r.roll(false,ONES)
		r.toggle(0)
		for k in range(1,9):
			expect(r.roll(false,ONES) and r.choosing(),"roll %d"%k)
			expect(Heat.value(r.s)==k and r.s.doubles==(0 if safe else clampi(k-4,0,2)),"double cap and risk")
		var before:=r.s.duplicate(true)
		expect(not r.roll() and not r.roll(true) and before==r.s,"both rerolls blocked, no RNG use")
		expect(r.bank() and Heat.value(r.s)==0 and r.s.tries==2,"bank at cap")
	var loaded:=game()
	loaded.roll(false,ONES)
	loaded.s.erase("rerolls26")
	loaded.s.series=21
	loaded.s.doubles=17
	var legacy:=Run.new("",0,loaded.s)
	expect(not legacy.can_roll(true) and legacy.s.doubles==2 and legacy.bank(),"old save can strike")

func bets()->void:
	for face in 6:
		var r:=game()
		r.roll(false,PAIRS)
		for i in 4:r.toggle(i)
		var pattern:=[1,1,2,2,face]
		var normal:=Run.new("",0,r.s.duplicate(true))
		normal.roll(false,pattern)
		var snap:=r.s.duplicate(true)
		expect(r.can_all_in() and not r.can_all_in(true) and snap==r.s,"pure check")
		expect(r.all_in(false,pattern) and r.last.wager26,"wager accepted")
		if normal.choosing():
			var base:float=normal.forecast().net
			expect(r.last.event=="bank" and r.last.attack.net==2.*base and r.s.tries==2,"auto x2 strike")
			expect(Save.save("wager.dat",r.s),"save wager")
			var copy:=Run.new("",0,Save.read("wager.dat"))
			copy.roll(false,PAIRS)
			copy.s.held=15
			expect(not copy.can_all_in() and not copy.s.wager26 and copy.forecast().net==70.,"wager spent across load")
		else:expect(r.s.phase=="lost" and r.s.tries==0 and r.last.event=="bust","all attempts lost")
	for mode in 4:
		var r:=game()
		r.roll(false,PAIRS)
		r.s.held=15
		match mode:
			0:r.s.shield=true
			1:r.s.tries=1
			2:r.s.active=[49]
			3:r.s.active=[53]
		var snap:=r.s.duplicate(true)
		expect(not r.all_in() and snap==r.s,"ineligible bet unchanged")

func guard_and_rescue()->void:
	var r:=game()
	r.roll(false,ONES)
	for i in range(1,9):
		r.roll(true,ONES)
		var gross:=floorf(Run.P.mul(r.total(),1.25 if i>=5 else 1.))
		var expected:=floorf(gross*(1. if i<6 else (.9 if i==6 else .8))+.00001)
		expect(r.forecast().net==expected,"heat guard %d"%i)
	r=game([142])
	r.s.path[4]=1
	r.roll(false,[1,1,1,2,3])
	r.s.held=7
	r.s.series=7
	r.roll(false,[1,1,1,2,5])
	expect(r.last.event=="rescue" and r.s.series==7 and Heat.value(r.s)==8,"rescue still heats")
	expect(Heat.limit(r.s)==9 and r.s.fight.valve_used26,"rescue consumes valve")
	r=game()
	r.s.bolts=2
	r.s.dice[0].etch[1]=11
	r.roll(false,[1,1,2,3,5])
	var hit:=r.forecast()
	expect(hit.damage==42 and hit.loss==13 and hit.net==29 and hit.removed==29,"third bolt forecast")
	r.bank()
	expect(r.s.bank==29 and r.last.score==42 and r.last.attack.net==29,"separate raw score")

func _initialize()->void:
	if "--qa" not in OS.get_cmdline_user_args():quit(1);return
	Save.prefix="user://qa26_heat_"
	old_loop()
	bets()
	guard_and_rescue()
	print("Heat26 ",good," checks, ",bad," failures")
	quit(int(bad>0))
