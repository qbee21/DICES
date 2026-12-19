extends SceneTree
const Run=preload("res://scripts/core/run.gd")
const Save=preload("res://scripts/core/storage.gd")
const M=Run.M
const C=Run.Combat
const R=Run.R
var checks:=0
var bad:=0

func expect(ok:bool,msg:String)->void:
	checks+=1
	if not ok:
		bad+=1
		if bad<20:print("FAIL ",msg)

func game(depth:int,kind:String,items:Array=[])->Run:
	var r:=Run.new("TACTICS")
	var s:=r.s
	s.stage=depth
	s.active=items
	for i in s.map[depth-1].size():
		if s.map[depth-1][i].type==kind:
			expect(r.start(i),"enter "+kind)
			break
	return r

const Risk=Run.Risk

func compare_patterns()->void:
	var r:=game(1,"fight")
	var s:=r.s
	for n in [4,5]:
		s.faces.resize(n)
		s.faces.fill(0)
		s.values.resize(n)
		var full:int=(1<<n)-1
		for k in int(pow(6,n)):
			var row:int=k
			var opts:=[]
			s.rule=2 if n==4 else int(k%3==0)
			s.path[5]=k%2
			s.locked=k%(full-1)+1
			for i in n:
				s.values[i]=row%6+1
				opts.append(1<<s.values[i])
				row=int(row/6.)
			var best:=Run.S.evaluate(s)
			for grade in 5:
				expect(Risk.legal(opts,full^s.locked,grade,s.rule,s.path[5]==1)==(best.reach>=grade),"match scoring %d / %d"%[k,grade])

func compare_rerolls()->void:
	var slowest:=0
	for case_id in 10:
		var r:=game(1,"fight")
		r.roll(false,[0,1,2,3,4])
		var s:=r.s
		s.held=1 if case_id==0 else 7
		s.locked=s.held if case_id>=2 else 0
		s.risk=case_id%4
		match case_id:
			1:s.dice[4].faces.fill(1)
			2:s.dice[3].etch[3]=3
			3:s.dice[3].etch[5]=5
			4:s.active=[52]
			5:s.active=[58]
			6:s.dice[4].etch[0]=10
			7:s.path[5]=1
			8:s.active=[53]
			9:s.active=[53,52,58]
		var original:=s.duplicate(true)
		var start:=Time.get_ticks_usec()
		var result:=Risk.odds(s,r.next_risk())
		slowest=maxi(slowest,Time.get_ticks_usec()-start)
		expect(s==original,"preview is pure")
		var misses:=0
		var rolls:=1296 if case_id==0 else 36
		for k in rolls:
			var forced:=[0,0,0,0,0]
			var row:int=k
			for i in 5:
				if s.held&(1<<i):continue
				forced[i]=row%6
				row=int(row/6.)
			var clone:=Run.new("",0,s.duplicate(true))
			if case_id>=8:
				clone.s.active.erase(53)
				clone.s.locked=clone.s.held
				for j in [3,4]:
					clone.s.faces[j]=forced[j]
					clone.s.values[j]=Run.D.face(clone.s,j,forced[j])
				Run.K.after_roll(clone.s,true,false)
				for joker in [3,4]:
					clone.s.joker=joker
					if Run.S.evaluate(clone.s).reach<r.next_risk():misses+=1
			else:
				clone.roll(false,forced)
				if clone.last.get("event")=="bust":misses+=1
		expect(result.misses==misses and result.outcomes==rolls*(2 if case_id>=8 else 1),"case %d count %d vs %d"%[case_id,result.misses,misses])
	print("Max sample time (us) ",slowest)

func penalties()->void:
	for ids in [[],[20],[39],[49]]:
		var r:=game(2,"pack",ids)
		r.roll(false,[3,3,3,1,5])
		r.bank()
		r.s.bolts=2
		var before:=r.s.duplicate(true)
		var loss:=Risk.loss(r.s)
		expect(before==r.s,"loss preview")
		r.bust()
		expect(before.bank-r.s.bank==loss,"loss per relic")
	var insured:=game(1,"fight")
	insured.roll(false,[1,1,1,3,4])
	insured.s.path[4]=1
	expect(insured.insured(),"insured before")
	insured.toggle(0)
	insured.toggle(1)
	insured.toggle(2)
	insured.roll(false,[1,1,1,2,3])
	expect(insured.s.rescued and not insured.insured() and not insured.s.busts,"insurance spent")

func survival()->void:
	var classic:=game(5,"boss")
	classic.s.tries=1
	expect(not classic.tactic("wager",0),"mode boundary")
	for stage in [5,10,15,20]:
		for j in 3:
			var r:=Run.new("EDGE",0,{},0,3)
			var s:=r.s
			s.stage=stage
			r.start(0)
			s.bolts=1
			s.defer=s.target
			expect(s.tries==1 and not r.tactic("wager",3) and not r.tactic("pin",1),"final controls")
			r.roll(false,[1,2,3,4,5])
			var normal:=r.forecast()
			var price:int=Run.R.payout(s,s.route)
			expect(r.tactic("wager",j),"pick")
			var copy:=s.duplicate(true)
			var hit:=r.forecast()
			expect(hit.matched==j and copy==s,"scoring mask and pure forecast")
			expect(hit.damage==(floor(r.total()*1.2+.000001) if j==0 else normal.damage),"power")
			expect(not hit.block and hit.prize==(3 if j==1 else 0) and hit.marks==(0 if j==2 else 1),"award")
			expect(r.tactic("wager",j) and r.forecast()==normal,"toggle off")
			r.tactic("wager",j)
			var clone:=Run.new("",0,s.duplicate(true))
			expect(clone.forecast()==hit and clone.bank(),"restore selected die")
			expect(r.bank() and not r.bank() and s==clone.s and s.paid_out==price+hit.prize and s.bolts==hit.marks,"one award")
	var fail:=Run.new("EDGE",0,{},0,3)
	fail.s.stage=5
	fail.start(0)
	fail.roll(false,[3,3,3,1,5])
	fail.tactic("wager",0)
	expect(fail.forecast().matched==-1,"unscored six")
	fail.tactic("wager",2)
	fail.s.bolts=2
	expect(fail.forecast().matched==2 and fail.forecast().cleared==0,"no refund on loss")
	fail.bank()
	expect(fail.s.bolts==2 and fail.s.phase=="lost","failed attempt")

func market_paths()->void:
	var r:=game(1,"fight")
	var s:=r.s
	M.generate(s)
	expect(M.paths_open(s),"first paid shop")
	s.chips=0
	var before:=s.duplicate(true)
	expect(not M.buy_path(s,63) and s==before,"no credit")
	s.chips=100
	M.refresh(s)
	expect(M.paths_open(s),"refresh keeps offer")
	s.goods[0]={"kind":"r","id":63,"price":4,"sold":false}
	var wallet:int=s.chips
	before=s.duplicate(true)
	expect(not M.buy_path(s,62) and s==before,"allowlist")
	expect(M.buy_path(s,63) and s.active==[63] and s.chips==wallet-4 and s.stats.path_relic==63,"match lowest price")
	expect(s.streams==before.streams and s.goods[0].sold and not M.buy(s,0),"no duplicate or redraw")
	expect(not M.buy_path(s,64) and not M.paths_open(s),"one purchase")
	for rid in [63,64,65]:
		var other:=game(1,"fight")
		other.s.chips=30
		M.generate(other.s,"rare")
		expect(not M.paths_open(other.s),"no path on gift")
		other.s.stage=3
		M.generate(other.s)
		expect(M.paths_open(other.s),"first on stage 3")
		other.s.stage=4
		M.generate(other.s)
		expect(not M.buy_path(other.s,rid),"expired")
	var chest:=game(1,"cache")
	M.buy(chest.s,2)
	M.generate(chest.s)
	expect(not M.paths_open(chest.s),"no second path after starter chest")
	var late:=game(5,"boss")
	M.generate(late.s)
	expect(not M.paths_open(late.s),"first boss closes sale")
	for kit in [0,7]:
		for diff in 5:
			s.kit=kit
			s.diff=diff
			for kind in ["face","points","level","multi","slot"]:
				expect(M.shop_price(s,kind)==int(Run.D.balance.upgrades[kind])+int(diff/2.)+2*int(kit==7 and kind in ["face","points","multi"]),"shelf price")

func _initialize()->void:
	market_paths()
	survival()
	compare_patterns()
	compare_rerolls()
	penalties()
	print("V10 ",checks," checks, ",bad," failures")
	quit(int(bad>0))
