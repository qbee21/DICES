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

func combat()->void:
	var r:=game(5,"boss")
	var s:=r.s
	expect(s.target==900 and not s.fight.has("cast"),"no enemy hand")
	r.roll(false,[3,3,3,1,5])
	var before:=s.duplicate(true)
	var hit:=r.forecast()
	expect(hit.damage==156 and not hit.block and hit.effect=="ice17","unmodified hit and frost")
	for i in 12:expect(r.forecast()==hit and s==before,"stable preview")
	for action in ["pin","flip","wager","jam"]:
		expect(not r.tactic(action,1) and s==before,"no boss command "+action)
	var name:="qa8-boss-"+str(Time.get_ticks_usec())
	expect(Save.save(name,s),"mid fight save")
	var clone:=Run.new("",0,Save.read(name))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Save.prefix+name))
	expect(clone.forecast()==r.forecast(),"restore plan")
	r.bank()
	clone.bank()
	expect(clone.s==s and s.fight.turn==1 and s.bank==156,"same reply")
	expect(r.iced(hit.marked) and s.streams==before.streams,"same freeze without enemy RNG")
	r=game(5,"boss")
	r.roll(false,[0,0,0,0,0])
	r.roll(true,[0,0,0,0,0])
	expect(r.s.fight.turn==0 and r.s.tries==3,"hot no reply")
	r.bank()
	expect(r.s.phase=="reward" and not r.s.fight.effect and not r.s.stats.counters.ice17,"lethal")
	r=game(5,"boss")
	r.s.shield=true
	r.bust()
	expect(r.s.fight.turn==0 and r.s.tries==3,"protected bust")
	r.bust()
	expect(r.s.fight.turn==1 and r.s.tries==2 and not r.s.fight.effect,"miss is not an attack")
	r.roll(false,[1,1,3,4,5])
	expect(r.forecast().effect=="ice17" and r.bank() and r.s.fight.effect=="ice17","first attack after a miss")

func migrate_boss_save()->void:
	var r:=game(5,"boss")
	r.roll(false,[1,1,2,3,5])
	var legacy:=r.s.duplicate(true)
	legacy.flips=2
	legacy.stats.phases=1
	legacy.streams.foe=42
	legacy.fight.merge({"cast":[6,2,4],"aim":6,"flip":2,"mask":4,"effect":"hex17","marked":2,"block":90.,"tax":2},true)
	var restored:=Run.new("",0,legacy)
	expect(restored.s==r.s and restored.forecast()==r.forecast(),"old boss save drops enemy dice and penalties")

func party()->void:
	var r:=game(2,"pack")
	var s:=r.s
	expect(s.fight.hp==[90.0,210.0],"split")
	r.roll(false,[3,3,3,1,5])
	var hit:=r.forecast()
	expect(hit.hp==[0.0,144.0] and hit.tax==0 and hit.block==21,"cleave thief")
	r.tactic("target",1)
	hit=r.forecast()
	expect(hit.hp==[39.0,0.0] and hit.tax==2 and not hit.block,"weak guard carry")
	r.bank()
	expect(s.bank==261 and s.fight.pick==0 and s.fight.tax==2,"new target")
	s.bolts=2
	r.bust()
	expect(s.fight.hp==[90.0,0.0] and s.bank==210,"no resurrect")
	expect(not r.tactic("target",1),"dead target")
	r.roll(false,[3,3,3,1,5])
	r.bank()
	expect(s.phase=="reward" and s.paid_out==6,"tax once")
	r=game(2,"pack")
	r.s.active=[49]
	r.bust()
	expect(r.s.fight.turn==0,"relic rescue")
	r=game(1,"fight")
	r.roll(false,[3,3,3,1,5])
	r.bank()
	r.s.bolts=2
	r.bust()
	expect(r.s.bank==109 and r.s.fight.hp==[91.0],"third bust")
	r=game(1,"fight")
	r.s.bolts=2
	r.s.dice[0].etch.fill(11)
	r.roll(false,[1,1,2,3,5])
	var cursed:=r.forecast()
	expect(cursed.loss>0 and cursed.hp[0]+cursed.bank==200,"curse forecast")
	r.bank()
	expect(r.s.fight.hp==cursed.hp and r.s.bank==cursed.bank,"curse bank")
	expect(r.s.fight.hp[0]+r.s.bank==200,"cursed reconciliation")

func relics()->void:
	var r:=game(5,"boss",[63])
	r.roll(false,[0,1,2,3,4])
	expect(r.forecast().effect=="ice17" and r.preview.mult==7.5,"lockpick")
	r=game(2,"pack",[64])
	expect(not r.tactic("jam",0),"wait for charge")
	r.roll(false,[1,1,2,3,5])
	r.toggle(0)
	r.roll(false,[1,1,2,3,5])
	r.roll(false,[1,1,2,3,5])
	expect(r.tactic("jam",0) and r.forecast().block==0,"ground rod")
	r.bank()
	expect(not r.tactic("jam",0),"once")
	r=game(5,"boss",[65])
	r.s.fight.block=100
	r.roll(false,[1,1,1,1,2])
	expect(r.forecast().damage==r.total() and r.forecast().pierce,"ram")
	r=game(1,"fight",[66])
	r.roll(false,[0,1,3,4,5])
	expect(r.preview.score==60,"eye")
	r=game(1,"fight",[67])
	r.s.chips=99
	r.roll(false,[1,1,3,4,5])
	expect(is_equal_approx(r.preview.mult,2.0),"gold cap")
	r=game(1,"fight",[68])
	r.s.bolts=2
	r.roll(false,[1,1,3,4,5])
	expect(r.preview.mult==3,"scar")

func roads()->void:
	for mode in 4:
		var r:=Run.new("V8",0,{},0,mode)
		var s:=r.s
		var rng:int=s.streams.dice
		expect(r.start(2) and s.phase=="shop" and s.free=="treasury","instant chest")
		expect(s.stats.rolls==0 and s.streams.dice==rng and s.goods.size()==3,"no throw")
		expect(s.goods.map(func(g):return g.id)==[63,64,65],"opening relics")
		var price:int=s.chips
		expect(M.buy(s,1) and not M.buy(s,0) and s.chips==price and s.levels[4]==2,"free single choice")
		r.advance()
		expect(s.stage==2 and s.trail==[2] and s.lane==2,"route memory")
		expect(not r.start(0) and not r.start(1),"enforce road")
		expect(R.accessible(s,2) and R.accessible(s,3),"road exits")
		expect(s.map[s.goal-1].size()==1 and s.map[s.goal-1][0].type=="boss","final boss")
		for stage in range(1,21):
			s.stage=stage
			for i in s.map[stage-1].size():
				var n:Dictionary=s.map[stage-1][i]
				var ids:Array=n.exits
				expect(ids.size()>=1 and ids.max()<R.width(stage+1,s.goal),"connection")
				if n.type=="cache":expect(R.payout(s,n)==0 and R.target(s,n,stage)==0,"free")
	var r:=game(1,"elite")
	r.roll(false,[0,0,0,0,0])
	r.bank()
	expect(r.s.bonus and r.s.phase=="reward","elite reward")
	r.advance()
	expect(r.s.free=="rare" and r.s.goods[0].price==0,"elite drop")

func _initialize()->void:
	var legacy:="qa8-legacy-"+str(Time.get_ticks_usec())
	expect(Save.save(legacy,{"version":7,"unlocked":3}),"legacy fixture")
	expect(Save.read(legacy).is_empty() and Save.read_file(Save.prefix+legacy,7).unlocked==3,"explicit legacy read")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Save.prefix+legacy))
	roads()
	combat()
	migrate_boss_save()
	party()
	relics()
	print("V8 ",checks," checks, ",bad," failures")
	quit(int(bad>0))
