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

func has(r:Run,name:String)->bool:
	for e in r.preview.log:
		if e[0]==name:return true
	return false

func _initialize()->void:
	Save.prefix="user://qa17_ranks_"
	for i in range(3,10):
		var r:=game(20,"boss",Run.K.SETS[i].duplicate())
		r.s.chips=16
		r.s.bolts=2
		r.roll(false,[0,1,2,3,5] if i==7 else [5,5,5,2,3])
		if i==8:expect(r.trick(1,3),"loaded die")
		r.s.series=3
		r.recalc()
		expect(r.s.synergies==[i+1] and has(r,"y"+str(i+1)),"set "+str(i))
		var before:=r.s.duplicate(true)
		r.forecast()
		r.exchange_preview(3)
		expect(before==r.s,"pure preview")
		r.s.muted=r.s.active[0]
		r.recalc()
		expect(not has(r,"y"+str(i+1)),"muted set")
	var shop:=Run.new("FORGE")
	var s:=shop.s
	s.route=s.map[0][0]
	s.stage=5
	s.chips=100
	for i in range(1,9):expect(M.give(s,i),"full bag")
	M.generate(s)
	var id:int=s.goods[4].id
	var wallet:int=s.chips
	expect(s.goods[4].rank==2 and M.buy(s,4) and s.chips==wallet-5,"forge")
	expect(not M.buy(s,4) and s.ranks[id]==2 and s.active.size()==5 and s.reserve.size()==3,"duplicate blocked")
	expect(M.give(s,id,7) and not M.give(s,id,7) and s.ranks[id]==3 and Run.Builds.bonus(s,id)==24,"cap")
	expect(Save.save("state.dat",s) and Save.read("state.dat")==s,"ranks round trip")
	for suffix in ["",".bak"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(Save.prefix+"state.dat"+suffix))
	expect(not M.give(s,70),"trophy excluded")
	var r:=game(20,"boss",[81])
	r.bust()
	r.bust()
	expect(r.s.chips==7,"once on bust")
	r=game(20,"boss",[87])
	for i in 2:
		r.roll(false,[0,1,2,3,5])
		r.bank()
	expect(r.s.chips==7,"once on solo")
	r=game(20,"boss",[51,89])
	r.roll(false,[0,1,2,3,5])
	expect(r.trick(1,1) and r.trick(1,2) and not r.trick(1,3),"two edits")
	r=game(20,"boss",[78,79])
	r.roll(false,[5,5,5,5,5])
	r.roll(true,[5,5,5,5,5])
	r.roll(true,[5,5,5,5,5])
	expect(has(r,"r78") and has(r,"r79"),"second reroll")
	r.roll(true,[5,5,5,5,5])
	expect(has(r,"r78") and not has(r,"r79"),"third reroll")
	r=game(20,"boss",[92])
	r.roll(false,[5,5,5,1,3])
	expect(r.preview.score==113,"first cursed roll")
	r.s.series=1
	r.recalc()
	expect(r.preview.score==321,"curse reversal")
	r=game(20,"boss",[93,91,83])
	expect(r.s.bolts==1 and R.payout(r.s,r.s.route)==8,"cursed costs")
	r.s.chips=4
	r.roll(false,[5,5,5,1,3])
	r.s.defer=r.s.target
	expect(r.bank() and r.s.paid_out==13,"poor purse")
	r=game(20,"boss",[84])
	r.s.dice[0].trait_id=23
	r.roll(false,[5,5,5,1,3])
	expect(r.preview.mult==24,"fire counted once")
	r.s.ranks[84]=2
	r.recalc()
	expect(is_equal_approx(r.preview.mult,26.88),"rank applied once")
	r.s.muted=84
	r.recalc()
	expect(r.preview.mult==6,"muted rank")
	print("V13 ",checks," checks, ",bad," failures")
	quit(int(bad>0))
