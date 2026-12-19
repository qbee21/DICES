extends "res://tests/v13.gd"

func store(active:Array=[])->Run:
	var r:=Run.new("SPECIAL")
	r.s.route=r.s.map[4][0]
	r.s.stage=5
	r.s.chips=99
	for id in active:M.give(r.s,id)
	M.generate(r.s)
	return r

func _initialize()->void:
	Save.prefix="user://qa17_sets_"
	var r:=game(20,"boss",[94,95])
	var ones:=[0,0,0,0,0]
	r.roll(false,ones)
	for i in 4:
		var before:=r.s.duplicate(true)
		var total:=r.hot_total()
		expect(total==(r.preview.score+r.s.temp)*(2 if i<3 else 1) and before==r.s,"chain forecast %s"%i)
		expect(r.roll(true,ones) and has(r,"y11") and total==r.s.temp,"chain payout")
	r=game(20,"boss",[94,42])
	r.s.temp=100.
	r.s.stats.trophies=[73]
	r.bust()
	expect(r.s.defer==90,"stack 40 + 25 + 25")
	r.s.temp=50.
	r.bust()
	expect(r.s.defer==110,"second bust adds 40 percent")
	r.roll(false,[1,1,2,3,5])
	var total:=r.total()
	var blocked:=r.forecast()
	expect(total==124 and r.bank() and r.s.defer==0 and r.last.attack==blocked,"deferred consumed once even against a shield")
	r=store([96,97])
	var s:=r.s
	expect(r.advance() and s.chips==102 and s.greed==1 and s.stats.skipped==1,"skip")
	expect(not r.advance() and s.chips==102,"skip single commit")
	for k in 7:
		M.generate(s)
		r.advance()
	expect(s.greed==6,"greed cap")
	r=store([96,97])
	M.refresh(r.s)
	expect(r.advance() and r.s.greed==0,"refresh disqualifies")
	r=store([96,97])
	M.generate(r.s,"treasury")
	expect(r.advance() and r.s.greed==0,"chest disqualified")
	r=game(20,"boss",[96,97])
	r.s.greed=2
	r.roll(false,[2,2,3,3,4])
	expect(has(r,"y12") and has(r,"r96"),"greed link")
	r=game(20,"boss",[98,99])
	expect(r.s.pact and r.s.tries==2,"bargain paid")
	r.s.tries=1
	r.roll(false,[2,2,2,4,3])
	expect(has(r,"y13") and has(r,"r98") and has(r,"r99"),"pact last")
	r=Run.new("DEBT")
	r.s.active=[98,19]
	r.s.debt=1
	var choice:Dictionary=r.s.map[0][0]
	var costs:=r.attempts_for(choice)
	expect(r.s.debt==1 and r.start(0) and r.s.tries==costs.tries and r.s.pact==costs.pact,"debt preview")
	r=Run.new("EDGE16",0,{},0,3)
	r.s.active=[98]
	r.start(0)
	expect(not r.s.pact and r.s.tries==1,"pact needs spare try")
	r=game(20,"boss",[100,101])
	r.roll(false,[0,5,5,1,2])
	expect(r.preview.id==4 and r.preview.resolved[0]==6 and r.s.values[0]==1 and has(r,"y14"),"reverse mirror")
	r.s.values=[1,1,6,6,6]
	r.s.faces=[0,0,5,5,5]
	r.s.muted=100
	r.recalc()
	expect(has(r,"r101") and not has(r,"y14"),"natural mixed hand")
	r=game(20,"boss",[52,100])
	r.roll(false,[0,0,0,0,5])
	expect(r.preview.id==8 and r.preview.resolved==[1,1,1,1,1],"two mirrors choose best")
	r.s.held=15
	var before:=r.s.duplicate(true)
	expect(Run.Risk.odds(r.s,4)=={"misses":4,"outcomes":6} and before==r.s,"dual mirror odds")
	r=game(20,"boss",[102,103])
	for k in 2:
		r.roll(false,[1,1,2,3,5])
		r.s.series=1
		r.recalc()
		expect(has(r,"y15") and has(r,"r103") and r.bank(),"pair")
	expect(r.s.chips==7,"one pair ticket")
	r=game(20,"boss",[104,105])
	r.roll(false,[0,1,2,3,4])
	expect(has(r,"r104") and has(r,"y16") and r.bank() and r.s.chips==8,"straight")
	r=game(20,"boss",[106,107])
	r.s.banks=2
	r.s.round_hands[2]=1
	r.s.round_hands[3]=1
	r.roll(false,[2,2,2,4,3])
	expect(has(r,"y17") and has(r,"r106") and has(r,"r107"),"new type")
	r.s.round_hands[4]=1
	r.recalc()
	expect(r.preview.id==1 and has(r,"y17"),"switch to unused solo five")
	r.s.round_hands[1]=1
	r.recalc()
	expect(not has(r,"y17") and not has(r,"r106"),"already used")
	r=game(20,"boss",[108,109])
	r.s.fight.block=100.
	r.roll(false,[1,1,2,3,5])
	expect(not r.forecast().pierce and has(r,"r109"),"shield before")
	r.s.series=1
	r.recalc()
	var attack:=r.forecast()
	expect(attack.pierce and has(r,"y18") and r.bank() and attack==r.last.attack,"shield preview commit")
	r=game(20,"boss",[110,111])
	r.roll(false,[1,1,2,3,5])
	expect(has(r,"r110") and not has(r,"r111") and is_equal_approx(r.preview.mult,.65),"blank quill")
	for i in 2:r.s.dice[i].etch[1]=1
	r.recalc()
	expect(has(r,"y19") and has(r,"r111") and r.preview.base==62,"etches")
	r=game(20,"boss",[112,113])
	r.s.chips=3
	r.roll(false,[1,1,2,3,5])
	before=r.s.duplicate(true)
	for i in 10:
		r.forecast()
		r.exchange_preview(0)
	expect(before==r.s and has(r,"y20") and r.strike_fee()==2,"idol preview")
	expect(r.bank() and r.s.chips==1 and not r.bank(),"one idol fee")
	r.roll(false,[1,1,2,3,5])
	expect(r.strike_fee()==0 and has(r,"r113") and not has(r,"y20"),"poor curse")
	for j in range(10,20):
		r=store(Run.K.SETS[j].duplicate())
		Run.K.discover(r.s)
		expect(j+1 in r.s.synergies,"new set")
		r.s.muted=r.s.active[0]
		expect(not Run.K.has_set(Run.D.relics(r.s),j),"muted")
		for rid in r.s.active:
			var row:Dictionary=Run.D.items["r"+str(rid)]
			expect(row.name.size()==2 and row.example.size()==2 and row.desc.size()==2,"localized item")
	r=store([102])
	s=r.s
	s.goods=[]
	before=s.duplicate(true)
	var offers:=M.order_board(s)
	expect(offers.size()==5 and offers==M.order_board(s) and s==before,"stable order")
	expect(offers[2].id==103 and offers[2].partner and offers[2].price==3,"partner discount")
	expect(not M.order(s,2,94) and before==s,"reject stale price")
	expect(M.order(s,2,103) and not M.order(s,2,103) and s.chips==96,"one order")
	M.refresh(s)
	expect(M.order_board(s).is_empty() and not M.skipping(s),"refresh cannot reset limit")
	expect(Save.save("state.dat",s) and Save.read("state.dat")==s,"saved order")
	for ext in ["",".bak"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(Save.prefix+"state.dat"+ext))
	r=store([1,2,3,4,5,6,7,8])
	before=r.s.duplicate(true)
	expect(not M.order(r.s,0,M.order_board(r.s)[0].id) and before==r.s,"full inventory")
	for i in 8:M.refresh(r.s)
	expect(M.refresh_price(r.s)==5,"refresh cap")
	for i in 80:
		r=store()
		r.s.key="ORDERS"+str(i)
		r.s.levels[2]=3
		M.generate(r.s)
		expect(r.s.goods[0].id==103 and r.s.goods[0].lead,"targeted pair")
		var seen:=[]
		for good in r.s.goods:
			if good.kind=="r":seen.append(good.id)
			if good.kind=="bag":seen.append_array(good.choices)
		for deal in M.order_board(r.s):
			expect(deal.id not in seen and deal.id not in r.s.owned,"no duplicates")
			seen.append(deal.id)
	print("V16 ",checks," checks, ",bad," failures")
	quit(int(bad>0))
