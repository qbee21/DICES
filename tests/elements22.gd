extends SceneTree

const Run=preload("res://scripts/core/run.gd")
const Gear=Run.Combat.Elements
const Save=preload("res://scripts/core/storage.gd")
var checks:=0
var bad:=0

func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:
		bad+=1
		print("FAIL ",msg)

func setup(items:Array,kind:String="fight")->Run:
	var r:=Run.new("GEAR")
	var s:=r.s
	check(Gear.equip(s,items) and not Gear.equip(s,[]),"equip once")
	s.stage=7
	for node in s.map[6]:
		if node.type==kind:
			var room:Dictionary=node.duplicate()
			room.art=kind
			r.begin_fight19(room)
			break
	s.tries=7
	s.defer=86.
	check(r.roll(false,[1,1,2,3,5]) and r.total()==100.,"hand")
	return r

func commit(r:Run)->Dictionary:
	var old:=r.s.duplicate(true)
	var hit:=r.forecast()
	check(hit==r.forecast() and old==r.s,"pure")
	check(r.bank() and r.last.attack==hit and r.s.bank==hit.bank,"commit")
	return hit

func _initialize()->void:
	if "--qa" not in OS.get_cmdline_user_args():quit(1);return
	Save.prefix="user://qa22_gear_"
	check(not Gear.equip(Run.new("day",0,{},0,1).s,["mint22"]),"daily")
	for invalid in [["mint22","mint22"],["bad"],Gear.NAMES]:
		check(not Gear.equip(Run.new("fail").s,invalid),"validation")
	var r:=setup(["frost22","ember22"],"pack")
	for i in 3:
		if i:
			r.s.fight.block=0.
			r.s.defer=86.
			r.roll(false,[1,1,2,3,5])
		var hit:=commit(r)
		check(hit.damage==[100.,110.,150.][i] and hit.block==81.,"heat and ice "+str(i))
	check(not r.s.fight.burn22,"heat spent")
	r=setup(["venom22","storm22"],"pack")
	r.s.series=3
	var first:Array=r.s.fight.hp.duplicate()
	var chain:=commit(r)
	check(chain.elements22.arc==54. and chain.damage==178. and first[1]-chain.hp[1]==54.,"chain")
	check(chain.hp[0]+chain.hp[1]+chain.bank==r.s.target,"conservation")
	r=setup(["shade22","mint22"])
	r.s.series=2
	r.s.chips=10
	var paid:=commit(r)
	check(paid.damage==180 and r.s.chips==8 and r.s.bolts==1,"dark bargain")
	r=setup(["shade22","mint22"])
	r.s.chips=3
	r.s.active=[112]
	r.s.series=2
	r.s.bolts=2
	var low:=commit(r)
	check(low.elements22.fee==0 and r.s.chips==1 and not r.s.bolts and low.loss>0,"fee priority and burn")
	r=setup([])
	for i in 5:
		if i==0:r.toggle(0)
		check(r.roll(i>0,[1,1,1,1,1]) and r.choosing(),"real reroll "+str(i))
	check(r.s.series==5 and r.forecast().elements22.bonus==25,"momentum")
	commit(r)
	check(not r.s.series,"cashout resets")
	r=setup(["ember22"])
	r.s.series=4
	r.bust()
	check(not r.s.series and not r.s.fight.get("burn22",0),"bust resets")
	for i in Gear.NAMES.size():
		for j in range(i+1,Gear.NAMES.size()):
			r=setup([Gear.NAMES[i],Gear.NAMES[j]])
			r.s.series=3
			var copy:=r.s.duplicate(true)
			r.estimate_power()
			check(copy==r.s,"scaling pure")
			check(Save.save("demo.dat",r.s),"save")
			var clone:=Run.new("",0,Save.read("demo.dat"))
			check(commit(r)==commit(clone) and r.s==clone.s,"reload")
	print("Elements22 ",checks," checks, ",bad," failures")
	quit(int(bad>0))
