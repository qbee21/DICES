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
		var flips:int=sealed.flips
		r.roll(false,PAIR)
		sealed.defer=2000.
		expect(r.bank() and not r.bank() and sealed.flips==flips+2,"bonus flip once")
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
	var r:=secret("winter17",0,6)
	r.s.tries=4
	r.roll(false,PAIR)
	var first:=r.forecast()
	expect(first.effect=="ice17" and first.marked==0,"ice first")
	r.tactic("pin",1)
	r.tactic("pin",2)
	expect(not r.forecast().effect,"break formation")
	r.tactic("pin",1)
	expect(r.forecast().effect=="ice17","pair remains")
	r.s.defer=520.
	expect(r.bank() and r.s.fight.second and r.s.fight.cast.count(r.s.fight.aim)==3,"cold phase two")
	r.roll(false,PAIR)
	r=restore(r)
	var old:=r.s.duplicate(true)
	expect(r.iced(0) and not r.toggle(0) and not r.trick(1,0) and not r.exchange(0) and old==r.s,"ice blocks edits")
	expect(r.toggle(1) and r.roll(false,PAIR) and not r.iced(0) and r.toggle(0),"reroll thaws")
	expect(r.s.stats.counters.ice17==1 and r.s.stats.phases==1,"applied once")
	r=secret("winter17")
	r.roll(false,[4,4,4,1,3])
	expect(not r.forecast().effect,"five saves")
	r=secret("winter17")
	r.roll(false,PAIR)
	r.bank()
	r.roll(false,[1,1,1,1,1])
	expect(r.roll(true,[1,1,1,1,1]) and not r.iced(0) and r.s.fight.turn==1,"hot dice clears ice")
	r=secret("winter17")
	r.roll(false,PAIR)
	r.bank()
	r.s.shield=true
	r.bust()
	expect(not r.iced(0) and r.s.fight.turn==1 and r.s.tries==2,"shielded bust clears temporary mark")

func curse()->void:
	var r:=secret("oracle17")
	r.roll(false,PAIR)
	r.s.defer=500.
	expect(r.bank() and r.s.fight.effect=="hex17" and r.s.fight.second,"curse applied")
	var f:Dictionary=r.s.fight
	expect(f.cast[0]==f.cast[1] and f.cast[0]+f.cast[2]==7,"trap")
	r.tactic("flip",2)
	expect(C.intent(r.s).rank==2,"trap triggered")
	r.tactic("flip",2)
	r.s.bolts=2
	r.roll(false,PAIR)
	var hit:=r.forecast()
	expect(hit.cursed and not hit.marks and hit.loss>0 and hit.bank==floor(r.s.bank*.7),"curse burns bank")
	var twin:=restore(r)
	var old:=r.s.duplicate(true)
	for i in 12:
		r.exchange_preview(i%5)
		expect(r.forecast()==hit and old==r.s,"preview stays pure")
	expect(r.bank() and twin.bank() and r.s==twin.s and r.s.bank==hit.bank and r.s.bolts==0,"same after reload")
	expect(r.s.fight.hp[0]+r.s.bank==r.s.target and r.s.stats.hex_hits==1,"no duplicate penalty")
	r=secret("oracle17")
	r.roll(false,PAIR)
	r.bank()
	r.roll(false,[3,1,1,2,5])
	expect(not r.forecast().cursed,"not a scoring die")
	r=secret("oracle17")
	r.roll(false,PAIR)
	r.bank()
	r.s.bolts=1
	r.s.dice[0].etch[1]=11
	r.roll(false,[1,1,1,1,1])
	expect(r.roll(true,PAIR) and r.s.fight.effect=="hex17","hot keeps hex")
	expect(r.forecast().cursed and r.forecast().marks==0 and r.forecast().loss>0,"two curses stack")
	r=secret("oracle17")
	r.roll(false,[2,2,2,1,3])
	expect(not r.forecast().effect,"triples save")
	r=secret("oracle17",3)
	r.roll(false,PAIR)
	expect(not r.forecast().effect and r.tactic("wager",1),"survival has no reply")
	r=secret("oracle17")
	r.roll(false,PAIR)
	r.s.fight.stun=true
	expect(not r.forecast().effect and not r.forecast().block,"jam stops status")

func phases()->void:
	for depth in [5,10,15,20]:
		for rival in [false,true]:
			var r:=Run.new("PHASE")
			r.s.stage=depth
			r.start(0,rival)
			var s:=r.s
			r.roll(false,PAIR)
			expect(not r.forecast().second and not r.forecast().effect,"phase one")
			for n in [1,2]:r.tactic("pin",n)
			expect(not C.preview(s,s.target*.5-1,r.preview).second,"above half")
			expect(C.preview(s,s.target*.5,r.preview).second,"exactly half")
			expect(not C.preview(s,s.target,r.preview).effect,"fatal")
			s.defer=s.target*.5
			expect(r.bank() and s.fight.second and s.stats.phases==1,"one transition")
			r.roll(false,PAIR)
			r.bank()
			expect(s.stats.phases==1 and not r.forecast().effect,"last try")
			var rows:=game(depth,"boss")
			rows.bust()
			expect(not rows.s.fight.second,"one miss")
			rows.bust()
			expect(rows.s.fight.second and not rows.s.fight.effect,"second enemy turn")
	var r:=game(5,"boss")
	r.roll(false,PAIR)
	r.s.defer=410.
	expect(r.forecast().effect=="ice17","king attacks on threshold")
	r.tactic("pin",1)
	expect(not r.forecast().effect,"one pin foils king")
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

func _initialize()->void:
	Save.prefix="user://qa17_rules_"
	gates()
	ice()
	curse()
	phases()
	print("V17 ",checks," checks, ",bad," failures")
	quit(int(bad>0))
