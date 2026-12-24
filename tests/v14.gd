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
	for depth in [5,10,15,20]:
		var rival:=alt(depth,[5,5,5,1,3])
		var plan:=rival.forecast()
		expect(plan.effect=="ice17" and not plan.tax and not plan.block and plan.damage==rival.total(),"rival frost")
		rival.s.defer=rival.s.target
		expect(not rival.forecast().effect and rival.bank() and not rival.s.fight.effect,"no lethal reaction")
		if depth<20:expect(not rival.advance() and rival.take_trophy(1),"cannot bypass trophy")
	for art in E.ELITES:
		var r:=game(10,"boss")
		r.s.route={"art":art,"type":"elite","elite":true}
		r.roll(false,[1,1,3,2,5])
		var hit:=r.forecast()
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
			if name=="crypt14":r.s.charge19=0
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
	expect(not E.allowed(safe.s,0),"cannot refill full charge")
	safe.s.charge19=0
	expect(E.act(safe.s,0) and safe.s.charge19==1 and safe.advance() and safe.s.free=="","still visit shop")
	safe=game(3,"fight")
	safe.bust()
	expect(not E.unlocked(safe.s),"safe closed")
	var tower:=game(4,"elite")
	tower.s.route.secret="tower14"
	tower.s.side.rerolls=1
	expect(not E.unlocked(tower.s),"one reroll")
	tower.s.side.rerolls+=1
	expect(E.unlocked(tower.s),"two rerolls")

func reward14()->void:
	var r:=game(1,"fight")
	r.roll(false,[0,0,0,0,0])
	var chips:int=r.s.chips
	var earned:int=r.s.stats.earned
	var stream:int=r.s.streams.gamble
	expect(r.bank() and r.s.phase=="reward" and r.s.paid_out>0,"reward ready")
	expect(r.s.chips==chips+r.s.paid_out and r.s.stats.earned==earned+r.s.paid_out,"full payout")
	r=restore(r)
	expect(r.advance() and r.s.phase!="reward","continue after reload")
	expect(r.s.chips==chips+r.s.paid_out and r.s.streams.gamble==stream,"keep payout once")

func _initialize()->void:
	Save.prefix="user://qa17_cases_"
	bosses14()
	rooms14()
	reward14()
	for suffix in ["",".bak"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(Save.prefix+"state.dat"+suffix))
	print("V14 ",checks," checks, ",bad," failures")
	quit(int(bad>0))
