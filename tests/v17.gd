extends "res://tests/v14.gd"

const B=Run.Boss
const PAIR=[1,1,2,3,5]

func secret(art:String,mode:int=0,kit:int=0)->Run:
	var r:=Run.new("SEAL",0,{},kit,mode)
	r.s.stage=5
	r.s.seals[5]=[art]
	expect(r.start(0,false,art),"secret entrance")
	return r

func gates()->void:
	for slot in [3,4]:
		var r:=Run.new("SAFE")
		var s:=r.s
		s.stage=slot
		var art:="oracle17" if slot==3 else "winter17"
		var index:=0
		for j in s.map[slot-1].size():
			if s.map[slot-1][j].has("secret"):index=j
		var before:=s.duplicate(true)
		expect(not r.start(index,false,art) and s==before,"no hidden on a common node")
		expect(r.start(index),"secret room route")
		s.side.rerolls=2
		r.roll(false,PAIR)
		s.defer=s.target*2.
		expect(r.bank() and s.phase=="reward" and s.seals[5]==[art],"seal from real victory")
		r=restore(r)
		while r.s.stage==slot:
			if Run.T.choices(r.s):r.take_trophy(0)
			expect(r.advance(),"proceed through secret")
		expect(r.s.stats.secrets==1,"one room only")
		var sealed:=r.s
		sealed.lane=-1
		sealed.stage=5
		before=sealed.duplicate(true)
		var node:=B.hidden(sealed,sealed.map[4][0],5,art)
		var expected:=floorf(1080.*R.Scaling.at(sealed,5)+.00001)
		expect(R.target(sealed,node,5)==expected and R.payout(sealed,node)==19 and sealed==before,"price preview")
		expect(not r.start(0,true,art) and not r.start(0,false,"boss1") and sealed==before,"invalid tiers")
		expect(r.start(0,false,art) and sealed.map[4][0].art=="boss1" and sealed.target==expected,"immutable map")
		sealed.charge19=0
		r.roll(false,PAIR)
		sealed.defer=2000.
		expect(r.bank() and not r.bank() and sealed.charge19==1 and not sealed.fight.effect,"no lethal freeze, recharge once")
		expect(sealed.paid_out==21 and sealed.stats.hidden[5]==art,"bonus chips once")
		expect(r.take_trophy(1) and not r.take_trophy(2),"trophies preserved")
		expect(not B.hidden(sealed,sealed.map[9][0],10,art),"own chapter only")
	var sprint:=Run.new("SPRINT",0,{},0,2)
	sprint.s.stage=7
	sprint.s.route={"secret":"crypt14"}
	B.unlock(sprint.s)
	B.unlock(sprint.s)
	expect(sprint.s.seals=={8:["oracle17"]},"short final gate")
	var r:=Run.new("EMPTY")
	r.s.stage=5
	var old:=r.s.duplicate(true)
	expect(not r.start(0,false,"winter17") and old==r.s,"no free seal")
	for slot in [3,4]:
		var miss:=Run.new("MISS")
		miss.s.stage=slot
		for j in miss.s.map[slot-1].size():
			if miss.s.map[slot-1][j].has("secret"):
				miss.start(j)
				break
		miss.s.busts=1
		miss.roll(false,PAIR)
		miss.s.defer=miss.s.target*2.
		expect(miss.bank() and miss.s.seals.is_empty(),"missed condition")

func ice()->void:
	for art in ["winter17","oracle17"]:
		var r:=secret(art,0,6)
		r.roll(false,PAIR)
		var first:=r.forecast()
		expect(first.effect=="ice17" and first.marked in range(5),"hidden boss frost")
		expect(r.bank() and r.s.stats.counters.ice17==1,"one freeze")
		r=restore(r)
		var slot:int=first.marked
		expect(r.iced(slot) and r.roll(false,[1,1,1,1,1]),"freeze saved before roll")
		var old:=r.s.duplicate(true)
		expect(not r.toggle(slot) and not r.trick(1,slot) and old==r.s,"ice blocks edits")
		expect(r.roll(true,[2,2,2,2,2]) and r.iced(slot) and r.s.faces[slot]==1,"hot dice preserve frost")
		r.s.shield=true
		r.bust()
		expect(not r.iced(slot) and not r.frozen_mask() and not r.s.held,"attempt ends frost")
		r.roll(false,PAIR)
		expect(not r.forecast().effect and r.s.stats.counters.ice17==1,"no second cast")

func elite_curse()->void:
	var r:=game(4,"elite")
	r.s.route.art="moth14"
	r.s.rule=0
	r.roll(false,PAIR)
	r.s.defer=floor(r.s.target*.5)
	expect(r.bank() and r.s.fight.effect=="hex17","moth still curses")
	r.s.bolts=2
	var faces:=PAIR.duplicate()
	faces[r.s.fight.marked]=1
	r.roll(false,faces)
	var hit:=r.forecast()
	expect(hit.cursed and not hit.marks and hit.loss>0,"curse burns bank")
	var twin:=restore(r)
	expect(r.bank() and twin.bank() and r.s==twin.s and r.s.bank==hit.bank,"curse after reload")
	expect(r.s.fight.hp[0]+r.s.bank==r.s.target and r.s.stats.hex_hits==1,"one penalty")

func targets()->void:
	for depth in [5,10,15,20]:
		for rival in [false,true]:
			var r:=Run.new("FROST")
			r.s.stage=depth
			r.start(0,rival)
			r.s.rule=2
			r.roll(false,PAIR)
			var hit:=r.forecast()
			expect(hit.marked in range(4) and hit.effect=="ice17","boss targets an available die")
			expect(not C.preview(r.s,r.s.target,r.preview).effect,"fatal hit")
	for stage in [4,9,14,19]:
		for asset in ["warden14","moth14"]:
			var mob:=Run.new("FOUR")
			mob.s.stage=stage
			mob.s.map[stage-1][0].art=asset
			mob.s.map[stage-1][0].challenge=2
			mob.start(0)
			mob.roll(false,PAIR)
			var hit:=mob.forecast()
			expect(hit.marked in range(4) and hit.effect==("ice17" if asset=="warden14" else "hex17"),"real target in four dice")

func ascent_powers()->void:
	for level in [3,6,8,9,10]:
		for art in ["boss1","boss2","boss3","boss4"]:
			var r:=Run.new("BOSS-POWERS",level)
			r.s.stage=5
			expect(r.start(0),"boss room")
			r.s.route.art=art
			expect(r.roll(false,PAIR),"boss opener")
			var before:=r.s.duplicate(true)
			var hit:=r.forecast()
			expect(r.forecast()==hit and r.s==before,"deterministic forecast")
			var expected: String={"boss1":"ice17","boss2":"","boss3":"hex17","boss4":"poison21"}[art] if level>=9 else "ice17"
			expect(hit.effect==expected,"counter by art and difficulty")
			var finish:=C.preview(r.s,r.s.target,r.preview)
			expect(not finish.effect and not finish.block,"no counter on winning strike")
			r.s.tries=1
			var last_try:=r.forecast()
			expect(not last_try.effect and not last_try.block,"no counter without a next attempt")
			r.s.tries=before.tries
			expect(r.bank(),"apply counter")
			r=restore(r)
			if expected:
				expect(r.s.fight.effect==expected and r.s.fight.marked==hit.marked,"saved die mark")
				continue
			expect(hit.block>0 and r.s.fight.repeat_hand==hit.hand,"saved conditional shield")
			expect(r.roll(false,PAIR),"same-hand roll")
			expect(r.forecast().barrier==hit.block,"same hand meets shield")
			var other:=r.preview.duplicate()
			other.id=4
			expect(C.preview(r.s,r.total(),other).barrier==0.,"different hand bypasses shield")
			r.s.shield=true
			r.bust()
			expect(not r.s.fight.has("repeat_hand") and not r.s.fight.block,"shield clears even after protected bust")

func _initialize()->void:
	Save.prefix="user://qa17_rules_"
	gates()
	ice()
	elite_curse()
	targets()
	ascent_powers()
	print("V17 ",checks," checks, ",bad," failures")
	quit(int(bad>0))
