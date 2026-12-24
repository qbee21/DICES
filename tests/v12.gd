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

func reload_run(r:Run)->Run:
	expect(Save.save("state.dat",r.s),"write QA save")
	var restored:=Save.read("state.dat")
	expect(restored==r.s,"checkpoint round trip")
	return Run.new("",0,restored)

func rewards()->void:
	for depth in [5,10,15]:
		for i in 3:
			var r:=game(depth,"boss",[1,2,3,4,5])
			r.s.reserve=[6,7,8]
			expect(not r.take_trophy(i),"no early choice")
			r.roll(false,[5,5,5,1,3])
			r.s.defer=r.s.target
			expect(r.bank() and r.s.phase=="reward","win")
			r=reload_run(r)
			var before:=r.s.duplicate(true)
			var options:=Run.T.choices(r.s)
			expect(options.size()==3 and not r.take_trophy(-1) and not r.take_trophy(3),"indices")
			expect(not r.advance() and before==r.s,"cannot skip")
			var chosen:int=options[i]
			expect(chosen==69+3*(int(depth/5.)-1)+i and Run.D.items["r"+str(chosen)].trophy,"chapter set")
			expect(r.take_trophy(i) and r.s.stats.trophies==[chosen] and chosen in r.s.stats.used,"receive")
			expect(before.active==r.s.active and before.reserve==r.s.reserve and before.streams==r.s.streams,"independent slots and no RNG")
			r=reload_run(r)
			expect(not r.take_trophy((i+1)%3) and not Run.T.choices(r.s),"no duplicate")
			expect(r.advance() and r.s.stats.trophies==[chosen],"next room")
	var last:=game(20,"boss")
	last.roll(false,[5,5,5,1,3])
	last.s.defer=last.s.target
	expect(last.bank() and last.s.phase=="victory" and not last.take_trophy(0),"no fourth pick")
	expect(last.advance() and last.advance(),"endless transition")

func scoring()->void:
	for data in [[69,[0,1,2,3,4],0],[70,[2,2,2,3,4],2],[71,[2,2,2,3,4],0],[75,[1,1,3,3,5],0],[76,[2,2,2,3,4],3],[77,[2,2,2,3,4],0]]:
		var r:=game(20,"boss")
		var rid:int=data[0]
		r.roll(false,data[1])
		r.s.series=data[2]
		r.s.chips=5
		r.recalc()
		var base:=r.preview.duplicate(true)
		r.s.stats.trophies=[rid]
		var before:=r.s.duplicate(true)
		r.recalc()
		var expected:float=base.score*1.5
		if rid==70:expected=base.score+base.base*4
		if rid==71:expected=base.score+base.mult*25
		expect(r.preview.score==floor(expected),"exact score "+str(rid))
		r.forecast()
		expect(before==r.s,"preview stays pure")
		expect(r.bank() and r.s.stats.trophy_hits.get(rid,0)==1,"one trigger "+str(rid))
	var low:=game(20,"boss")
	low.roll(false,[0,1,1,2,5])
	low.s.chips=6
	low.s.series=1
	low.recalc()
	var old:float=low.preview.score
	low.s.stats.trophies=[69,70,71,75,76,77]
	low.recalc()
	expect(old==low.preview.score,"inactive conditions")
	var hot:=game(20,"boss")
	hot.s.stats.trophies=[69]
	hot.roll(false,[0,1,2,3,4])
	expect(hot.roll(true,[0,1,2,3,4]) and hot.s.stats.trophy_hits.get(69)==1,"hot dice transfer")
	expect(hot.bank() and hot.s.stats.trophy_hits.get(69)==2,"hot dice second hand")

func utility()->void:
	var r:=game(15,"boss")
	r.s.stats.trophies=[72]
	r.roll(false,[5,5,1,3,0])
	expect(r.bank() and not r.s.stats.trophy_hits,"no frozen bonus on opener")
	r=reload_run(r)
	r.roll(false,[1,1,1,1,1])
	var boosted:float=r.preview.base
	r.s.stats.trophies=[]
	r.recalc()
	expect(boosted==r.preview.base+25.,"frozen die in scoring hand")
	r.s.stats.trophies=[72]
	r.recalc()
	expect(r.bank() and r.s.stats.trophy_hits.get(72)==1,"one trophy trigger")
	for items in [[],[42]]:
		var saved:=game(15,"boss",items)
		saved.s.stats.trophies=[73]
		saved.s.temp=403.
		saved.bust()
		expect(saved.s.defer==(201 if items else 100),"bank first bust")
		saved.s.temp=800.
		saved.bust()
		expect(saved.s.stats.trophy_hits.get(73)==1,"first bust only")
	for items in [[],[65]]:
		var shield:=game(20,"boss",items)
		shield.s.stats.trophies=[74]
		shield.s.fight.block=91.
		shield.roll(false,[5,5,5,5,3])
		var hit:=shield.forecast()
		expect((hit.pierce and not hit.cracked) if items else (hit.cracked and hit.barrier==45),"shield priority")
		expect(shield.bank() and shield.s.stats.trophy_hits.get(74,0)==int(not items),"shield trigger")

func edges()->void:
	var sprint:=Run.new("TACTICS",0,{},0,2)
	sprint.s.stage=8
	sprint.s.stats.trophies=[70]
	expect(sprint.start(0) and sprint.s.route.art=="boss2","sprint gate")
	sprint.roll(false,[5,5,5,1,3])
	sprint.s.defer=sprint.s.target
	expect(sprint.bank() and sprint.s.phase=="victory" and not sprint.take_trophy(0),"sprint final")
	expect(sprint.advance() and not Run.T.choices(sprint.s),"no extra pick at eight")
	var shield:=game(20,"boss")
	shield.roll(false,[5,5,5,1,3])
	shield.s.fight.block=10000.
	expect(not shield.forecast().damage,"blocked hit")
	shield.s.fight.block=0.
	shield.s.tries=1
	expect(not shield.forecast().effect and not shield.forecast().block,"no final reply")
	var buyer:=game(15,"boss")
	buyer.roll(false,[5,5,5,1,3])
	buyer.s.defer=buyer.s.target
	var wallet:int=buyer.s.chips
	expect(buyer.bank() and buyer.s.chips==wallet+buyer.s.paid_out,"lethal payout")
	expect(not buyer.bank() and buyer.s.chips==wallet+buyer.s.paid_out,"no double pay")
	var first:=game(10,"boss")
	first.s.stats.trophies=[71]
	first.roll(false,[5,5,5,1,3])
	expect(first.preview.id==4 and not first.s.stats.trophy_hits,"passive shown")
	first.bust()
	expect(not first.s.stats.trophy_hits,"discarded hand excluded")
	expect(not M.give(first.s,71) and not M.move(first.s,71,true),"trophy outside market")
	var daily:=Run.new("20261218",0,{},0,1)
	daily.s.stage=5
	expect(daily.start(0),"daily gate")
	daily.roll(false,[5,5,5,1,3])
	daily.s.defer=daily.s.target
	expect(daily.bank() and daily.take_trophy(1) and daily.s.stats.trophies==[70],"daily reward")

func _initialize()->void:
	Save.prefix="user://qa17_core_"
	rewards()
	scoring()
	utility()
	edges()
	for suffix in ["",".bak"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Save.prefix+"state.dat"+suffix))
	print("V12 ",checks," checks, ",bad," failures")
	quit(int(bad>0))
