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

const E=Run.E

func restore(r:Run)->Run:
	expect(Save.save("state.dat",r.s),"save")
	var state:=Save.read("state.dat")
	expect(state==r.s,"load")
	return Run.new("",0,state)

func alt(stage:int,faces:Array)->Run:
	var r:=Run.new("ALT")
	r.s.stage=stage
	var before:=r.s.duplicate(true)
	var node:=R.rival(r.s.map[stage-1][0])
	var health:=R.target(r.s,node,stage)
	expect(before==r.s and R.payout(r.s,node)==15,"boss preview")
	expect(r.start(0,true) and r.s.route.art==node.art and r.s.target==health and r.s.map[stage-1][0]!=node,"rival accepted")
	r.roll(false,faces)
	return r

func bosses14()->void:
	var invalid:=Run.new("ALT")
	var before:=invalid.s.duplicate(true)
	expect(not invalid.start(0,true) and invalid.s==before,"no rival on normal room")
	var r:=alt(5,[5,5,5,1,3])
	expect(r.forecast().tax==2,"raven")
	r=alt(5,[0,0,0,1,3])
	expect(not r.forecast().tax,"one saves wallet")
	r.s.defer=r.s.target
	expect(r.bank() and not r.gamble(1) and r.take_trophy(1),"cannot bypass trophy")
	r=alt(10,[1,1,1,0,3])
	expect(not r.forecast().block,"only scored dice count")
	r=alt(10,[2,2,2,0,3])
	expect(r.forecast().block==floor(r.s.target*.32),"odd")
	r=alt(15,[5,5,5,0,3])
	expect(r.forecast().tax==3,"hound bites")
	r.tactic("pin",1)
	r.tactic("pin",2)
	expect(not r.forecast().tax,"pins")
	r=alt(15,[1,1,2,2,3])
	expect(not r.forecast().tax,"four dice")
	r=alt(20,[5,5,5,1,3])
	r.tactic("pin",1)
	r.tactic("pin",2)
	expect(not r.forecast().repeated and r.bank(),"first hand")
	r=restore(r)
	r.roll(false,[2,2,2,1,3])
	var hit:=r.forecast()
	expect(hit.repeated and hit.damage==floor(floor(r.total()*.5)*1.1+.00001),"repeat after save")
	r.s.tries=1
	expect(not r.forecast().block and r.forecast().repeated,"last turn")
	expect(r.bank() and r.last.score==floor(r.last.preview.score*.5),"half damage")
	for art in E.ELITES:
		r=game(10,"boss")
		r.s.route={"art":art,"type":"elite","elite":true}
		r.roll(false,[1,1,3,2,5])
		hit=r.forecast()
		expect(hit.block>0 or hit.tax==2,"elite response")
		r.s.series=1
		r.s.values=[5,5,5,1,3]
		r.recalc()
		expect(not r.forecast().block and not r.forecast().tax,"elite counter")

func rooms14()->void:
	var found:={}
	for j in 35:
		var r:=Run.new("ROAD"+str(j))
		for row in r.s.map:
			for node in row:
				if E.special(node.room):found[node.room]=true
				if node.has("secret"):found[node.secret]=true
				if node.art in E.ELITES:found[node.art]=true
	for name in E.ELITES+E.STORIES+E.DEALERS+E.SECRETS:expect(found.has(name),"appears on map "+name)
	for name in E.STORIES+E.DEALERS+E.SECRETS:
		for i in 2:
			var r:=Run.new("ROAD")
			M.give(r.s,79)
			r.s.chips=10
			r.s.bolts=1
			Run.Rooms.enter(r.s,name)
			r=restore(r)
			var before:=r.s.duplicate(true)
			expect(not E.act(r.s,2) and E.allowed(r.s,i) and r.s==before,"preview "+name)
			expect(Run.Rooms.act(r.s,0,0,0,i) and r.s.event.done and r.s.stats.events==1,"choice "+name)
			expect(before.streams==r.s.streams,"no new roll")
			r=restore(r)
			before=r.s.duplicate(true)
			expect(not E.act(r.s,1-i) and before==r.s,"no second purchase")
	var poor:=Run.new("LIMIT")
	poor.s.chips=0
	E.enter(poor.s,"dealer14")
	expect(not E.act(poor.s,0) and not E.act(poor.s,1) and not poor.s.event.done,"no money")
	poor.s.chips=7
	poor.s.active=[1,2,3,4,5]
	poor.s.reserve=[6,7,8]
	poor.s.uses=[[1,1],[2,1]]
	expect(not E.act(poor.s,0) and not E.act(poor.s,1) and poor.s.chips==7,"no space")
	var safe:=game(3,"fight")
	safe.roll(false,[0,0,0,0,0])
	safe.bank()
	expect(E.unlocked(safe.s) and safe.advance() and safe.s.free=="crypt14","unlock safe")
	expect(E.act(safe.s,0) and safe.s.flips==2 and safe.advance() and safe.s.free=="","still visit shop")
	safe=game(3,"fight")
	safe.bust()
	expect(not E.unlocked(safe.s),"safe closed")
	var tower:=game(4,"elite")
	tower.s.route.secret="tower14"
	tower.s.side.rerolls=1
	expect(not E.unlocked(tower.s),"one reroll")
	tower.s.side.rerolls+=1
	expect(E.unlocked(tower.s),"two rerolls")

func gamble14()->void:
	var r:=game(1,"fight")
	r.roll(false,[0,0,0,0,0])
	r.bank()
	var before:=r.s.duplicate(true)
	var price:=E.stake(r.s)
	expect(price==int(r.s.paid_out/2.) and not r.gamble(-1) and r.s==before,"invalid")
	var twin:=restore(r)
	expect(r.gamble(0) and twin.gamble(1),"take chance")
	expect(r.s.fight.gamble.die==twin.s.fight.gamble.die and r.s.chips+twin.s.chips==2*before.chips,"complementary")
	expect(absi(r.s.chips-before.chips)==price and r.s.stats.earned==before.stats.earned+maxi(0,r.s.chips-before.chips),"wallet")
	for key in before.streams:
		expect((before.streams[key]!=r.s.streams[key])==(key=="gamble"),"isolated "+key)
	r=restore(r)
	before=r.s.duplicate(true)
	expect(not r.gamble(1) and E.stake(r.s)==0 and r.s==before,"once")
	expect(r.advance() and not r.gamble(1),"closed")

func _initialize()->void:
	Save.prefix="user://qa17_cases_"
	bosses14()
	rooms14()
	gamble14()
	for suffix in ["",".bak"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(Save.prefix+"state.dat"+suffix))
	print("V14 ",checks," checks, ",bad," failures")
	quit(int(bad>0))
