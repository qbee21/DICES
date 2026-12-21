extends SceneTree
const Run=preload("res://scripts/core/run.gd")
const S=preload("res://scripts/core/scoring.gd")
const D=preload("res://scripts/core/data.gd")
const M=preload("res://scripts/core/market.gd")
const R=preload("res://scripts/core/routes.gd")
const Save=preload("res://scripts/core/storage.gd")
var passed:=0
var failed:=0
func eq(a,b,label:String)->void:
	if a==b:passed+=1
	else:
		failed+=1
		if failed<10:print("FAIL ",label," ",a," vs ",b)
func _initialize()->void:
	for test in ["replay","branches","evolution","relics_faces","risk"]:
		if call(test)!=true:eq(false,true,test)
	print("V7 ",passed," passed, ",failed," failed")
	quit(int(failed>0))
func game(ids:Array=[])->Run:
	var r:=Run.new("TEST7")
	r.s.active=ids
	r.start(0)
	r.s.target=1e10
	return r
func risk()->bool:
	var r:=game()
	r.roll(false,[1,1,1,2,3])
	r.toggle(0)
	r.roll(false,[1,0,2,3,5])
	eq(r.next_risk(),1,"rising risk")
	r.roll(false,[1,0,2,3,5])
	eq(r.s.tries,2,"no safe single")
	r=game()
	r.roll(false,[1,2,3,4,0])
	r.toggle(0)
	for i in 5:
		eq(r.next_risk(),i,"grade")
		r.roll(false,[1,1,1,1,1])
	eq([r.s.streak,r.s.doubles],[19,1],"risk payout includes heat at 4 and 5")
	r.toggle(1)
	eq(r.next_risk(),0,"reset")
	r.toggle(1)
	eq(r.next_risk(),4,"undo")
	r.roll(true,[0,1,2,3,4])
	eq(r.s.risk,0,"hot reset")
	return true

func relics_faces()->bool:
	var r:=game([51,56,57])
	r.roll(false,[1,1,2,3,4])
	eq(r.trick(-1,0),true,"nudge")
	eq(r.trick(1,0),false,"spent")
	r.toggle(0)
	r.roll(false,[0,0,1,2,3])
	eq(r.trick(3,0),true,"release")
	r.trick(2,0)
	r.bank()
	r.roll(false,[3,3,4,0,2])
	eq(r.s.values[0],1,"glue")
	r=game([52])
	r.roll(false,[0,0,0,0,5])
	eq(r.preview.score,12060,"mirror")
	r=game([53])
	r.roll(false,[0,0,0,0,0])
	eq(r.s.joker>=0,true,"joker")
	r=game([54,55,61,62])
	r.s.tries=2
	r.bust()
	r.roll(false,[0,0,0,0,0])
	eq(r.preview.score,12060*3*5*3*2,"stack")
	r=game([58])
	r.roll(false,[1,1,2,2,3])
	r.toggle(0)
	r.roll(false,[2,3,3,4,4])
	eq(r.s.values[1],2,"twins")
	r=game([59])
	r.roll(false,[1,1,2,3,5])
	eq(r.preview.score,50,"swap")
	r=game([60])
	M.generate(r.s)
	eq(M.buy(r.s,2,0,0,1,2,0,true),true,"trade")
	eq([r.s.chips,r.s.debt],[5,1],"cost")
	r.advance()
	r.start(0)
	eq(r.s.tries,2,"debt")
	for f in range(1,12):
		r=game()
		M.upgrade(r.s,"etch",f,0,0,1,2,0)
		if f==9:r.s.dice[1].bonus[0]=10
		r.roll(false,[0,0,0,0,0])
		var preview:Dictionary=r.preview
		var copy:=var_to_bytes(r.s)
		eq(S.evaluate(r.s),preview,"pure")
		eq(var_to_bytes(r.s),copy,"immutable")
		if f==2:eq(preview.mult,15,"fire")
		if f in [5,10]:
			r.s.values[0]=6
			r.recalc()
			eq(r.preview.id,8,"wild")
		if f==6:eq(preview.mult,24,"glass")
		if f==7:
			r.bust()
			eq(r.s.dice[0].bonus[0],12,"vampire")
			continue
		if f==8:eq(preview.base,1011,"grow")
		if f==9:eq(preview.base,1024,"blank")
		r.bank()
		if f==1:eq(r.s.chips,6,"gold")
		if f==4:eq(r.s.frozen.size(),1,"ice")
		if f==11:eq(r.s.bolts,1,"curse")
	r=game([4,15,38,36,37,45,50,48])
	eq(r.s.synergies,[1,2,3],"discover")
	r.roll(false,[0,0,0,0,0])
	r.bank()
	eq(r.s.dice[2].points,25,"big bang")
	return true

func evolution()->bool:
	for k in 10:
		var r:=Run.new("SETS",0,{},k)
		var twin:=Run.new("SETS",0,{},k)
		eq(r.s,twin.s,"seeded kit")
		r.start(0)
		eq(r.s.tries,2 if k==1 else 3,"kit tries")
		r.roll()
		eq(r.choosing(),true,"first roll")
	var r:=game()
	eq(r.evolve(2,1),false,"too early")
	r.s.levels[2]=5
	r.roll(false,[1,1,2,3,5])
	r.evolve(2,1)
	eq(r.preview.base,78,"twin pair")
	r.s.levels[2]=10
	r.evolve(2,3)
	r.bank()
	eq(r.s.tries,3,"rebate")
	r=game()
	r.s.levels[5]=5
	r.evolve(5,1)
	r.roll(false,[4,5,0,1,2])
	eq(r.preview.id,5,"wrap straight")
	r=game()
	r.s.levels[4]=5
	r.evolve(4,1)
	r.roll(false,[1,1,1,2,5])
	for i in 3:r.toggle(i)
	r.roll(false,[1,1,1,2,3])
	eq([r.s.tries,r.s.rescued,r.preview.id],[3,true,4],"insured triple")
	r=game()
	r.s.levels[2]=10
	r.evolve(2,3)
	r.evolve(2,1)
	r.roll(false,[1,1,2,3,5])
	var old:float=r.preview.score
	r.bank()
	r.roll(false,[1,1,2,3,5])
	eq(r.preview.score,floor(old*1.5),"chain")
	return true

func branches()->bool:
	var bad:=0
	var rooms:={}
	for j in 500:
		var r:=Run.new("ROUTE"+str(j))
		var twin:=Run.new("ROUTE"+str(j))
		twin.start(0)
		twin.roll()
		if twin.s.map!=r.s.map:bad+=1
		for i in 20:
			r.s.stage=i+1
			var row:Array=r.s.map[i]
			var reached:={}
			var low:=-1
			for k in row.size():
				var node:Dictionary=row[k]
				rooms[node.room]=true
				if node.lane!=k or node.exits.is_empty():bad+=1
				for dest in node.exits:
					if dest<low:bad+=1
					low=dest
					reached[dest]=true
				if i<19:
					r.s.lane=k
					r.s.stage=i+2
					for j2 in r.s.map[i+1].size():
						if R.accessible(r.s,j2)!=(j2 in node.exits):bad+=1
			if i<19 and reached.size()!=r.s.map[i+1].size():bad+=1
			if i%5==4 and (row.size()!=1 or row[0].type!="boss"):bad+=1
	print("500 seeds / 10000 rows, rejects ",bad)
	eq(bad,0,"paths")
	for room in Run.Rooms.NAMES:
		eq(rooms.has(room),true,room)
		var r:=game([2,4,5])
		var s:=r.s
		s.owned=s.active.duplicate()
		s.dice[0].trait_id=25
		Run.Rooms.enter(s,room)
		if room in ["vault","black","lab"]:
			eq(s.phase,"shop","market")
			s.chips=99
			eq(M.buy(s,0),true,"prize")
			eq(M.buy(s,1),false,"only one")
		else:
			eq(Run.Rooms.act(s,2,4,0,1),true,room)
			eq(Run.Rooms.act(s,2,4,0,1),false,"once")
		r.advance()
		eq(s.phase,"map","return")
	for id in 7:
		var r:=Run.new("DEAL")
		var s:=r.s
		s.missions[0]=id
		Run.C.choose(s,true)
		r.start(0)
		s.side.attempts=1
		s.side.hot=2
		s.side.rerolls=5
		s.side.houses=2
		s.bank=s.target*4
		r.finish_attempt()
		eq([s.stats.contracts,s.phase],[1,"reward"],"contract")
		r.advance()
		for j in 3:
			if s.phase!="map":r.advance()
		eq(s.phase,"map","prizes end")
	var r:=game()
	r.s.contract=5
	r.s.bank=r.s.target
	r.finish_attempt()
	eq(r.s.phase,"push","over target")
	r.push(true)
	r.s.bank*=4
	r.finish_attempt()
	eq(r.s.market_credit,true,"free refresh")
	return true

func replay()->bool:
	var r:=game([52,53,51,60])
	for d in r.s.dice:d.etch.fill(5)
	r.roll(false,[2,3,4,0,1])
	eq(r.preview.id,8,"five wild")
	eq(r.preview.score,12060,"wild thousand")
	r.toggle(0)
	var name:="qa7-replay-"+str(Time.get_ticks_usec())
	eq(Save.save(name,r.s),true,"save v7")
	var b:=Run.new("",0,Save.read(name))
	eq(b.preview,r.preview,"wild load")
	r.roll()
	b.roll()
	eq(r.s,b.s,"after item RNG")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Save.prefix+name))
	var texts:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://localization/text.json"))
	for id in D.items:
		var item:Dictionary=D.items[id]
		eq(item.name.size()==2 and item.desc.size()==2 and ResourceLoader.exists("res://assets/icons/"+id+".svg"),true,"content "+id)
	for key in texts:
		if texts[key].size()!=2 or not texts[key][0] or not texts[key][1]:eq(false,true,key)
	r=game([4,15,38])
	r.s.series=1
	r.roll(false,[0,0,0,0,0])
	eq(r.preview.mult,53.75,"electromagnet")
	r=game([36,37])
	r.roll(false,[5,5,0,0,0])
	eq(r.preview.mult,72,"eclipse")
	r=game()
	r.s.levels[3]=5
	r.evolve(3,2)
	r.roll(false,[1,1,2,2,4])
	r.bank()
	eq(r.s.chips,6,"golden hand")
	r=game()
	r.s.levels[8]=5
	r.evolve(8,1)
	r.roll(false,[2,2,2,2,2])
	r.bank()
	eq(r.s.cost[3],15,"five growth")
	r=game()
	r.s.levels[6]=5
	r.s.active=[6,8]
	r.evolve(6,1)
	r.roll(false,[0,0,0,1,1])
	eq(r.preview.mult,27,"house bonus")
	r=Run.new("PATH")
	r.s.lane=0
	r.s.stage=2
	eq(r.start(2),false,"closed branch")
	r.s.stage=1
	r.s.map[0][1].challenge=2
	r.s.contract=3
	eq(r.start(1),false,"conflict")
	eq(r.start(0),true,"route available")
	r=Run.new("GOAL",0,{},0,3)
	r.start(0)
	eq(r.s.tries,1,"survival")
	r=Run.new("GOAL",0,{},0,2)
	eq(r.s.goal,8,"sprint")
	return true
