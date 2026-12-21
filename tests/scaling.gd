extends SceneTree

const Run=preload("res://scripts/core/run.gd")
const R=Run.R
const Scaling=R.Scaling
const P=Run.P
var checks:=0
var bad:=0

func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:
		bad+=1
		print("FAIL ",msg)

func formula()->bool:
	check(Scaling.factor(0.,100.)==.85,"no damage")
	check(is_equal_approx(Scaling.factor(50.,100.),.85),"lower bound")
	check(is_equal_approx(Scaling.factor(100.,100.),1.),"reference")
	check(is_equal_approx(Scaling.factor(200.,100.),pow(2.,.35)),"partial adaptation")
	check(is_equal_approx(Scaling.factor(400.,100.),1.5),"upper bound")
	check(is_equal_approx(Scaling.factor(P.from_log(500.),P.from_log(499.)),1.5),"encoded scores")
	check(is_equal_approx(Scaling.factor(P.from_log(499.),P.from_log(500.)),.85),"encoded weak build")
	check(is_equal_approx(Scaling.power([1.,2.,3.,1000000.]),2.3),"outlier outside percentiles")
	var throws:=Scaling.throws()
	for i in 5:
		for side in 6:
			var count:=0
			for draw in throws:count+=int(draw[i]==side)
			check(count*6==throws.size(),"balanced physical sides")
	var r:=Run.new("BASE")
	check(is_equal_approx(r.estimate_power(),Scaling.reference_power(1)),"plain build")
	check(R.target(r.s,r.s.map[0][0],1)==200.,"first stage unchanged")
	check(Scaling.reference_power(21)==P.mul(Scaling.reference_power(20),Run.D.balance.endless),"endless curve")
	return true

func probe()->bool:
	var r:=Run.new("PROBE")
	var plain:=r.estimate_power()
	r.s.dice[1].etch.fill(8)
	r.s.dice[2].etch.fill(3)
	r.s.active=[53,114,95,98]
	for die in r.s.dice:die.trait_id=8
	var before:=r.s.duplicate(true)
	var power:=r.estimate_power()
	check(power>plain and power==r.estimate_power(),"perks and deterministic rerolls")
	check(r.s==before and not r.preview and not r.last,"no changes to original")
	r.s.streams=Run.D.streams("DIFFERENT")
	check(r.estimate_power()==power,"sampling independent of run streams")
	check(Scaling.sample_count(r.s.dice)==36,"normal sampling")
	r.s.dice[0].etch.fill(5)
	r.s.dice[1].etch.fill(10)
	check(Scaling.sample_count(r.s.dice)==12,"wild and rainbow sampling")
	r.s.dice[2].etch.fill(5)
	check(Scaling.sample_count(r.s.dice)==6,"extreme sampling")
	return true

func stages()->bool:
	for mode in 4:
		var r:=Run.new("COMPARE",2,{},0,mode)
		var s:=r.s
		check(r.start(2) and Run.M.buy(s,1),"free shop")
		for die in s.dice:die.points=10000
		var streams:Dictionary=s.streams.duplicate()
		check(r.advance() and s.stage==2 and s.phase=="map","enter second stage")
		check(s.streams==streams and s.stats.rolls==0,"map entry does not roll")
		check(is_equal_approx(Scaling.at(s,2),1.5),"build after shop")
		var node:Dictionary=s.map[1][2]
		var original:=s.duplicate(true)
		original.erase("adaptation")
		var hp:=R.target(s,node,2)
		check(hp>R.target(original,node,2),"strong build increases target")
		check(R.target(s,s.map[4][0],5)==R.target(original,s.map[4][0],5),"future preview")
		check(R.target(s,s.map[0][2],1)==0.,"cache stays free")
		check(R.target(s,node,2)==hp,"repeated preview does not reroll target")
		var restored:=Run.new("",0,bytes_to_var(var_to_bytes(s)))
		check(restored.s==s and restored.start(2) and restored.s.target==hp,"map save to fight")
		check(restored.s.fight.hp.reduce(func(a,b):return a+b)==hp,"health distribution")
		restored.roll(false,[0,0,0,0,0])
		check(Run.new("",0,restored.s.duplicate(true)).s.target==hp,"fight save")
		var old:=Run.new("",0,original)
		check(old.s.adaptation==s.adaptation and old.start(2) and old.s.target==hp,"legacy map save")
	return true

func loadout()->bool:
	# SIM6 in 0.24 offered Twins in the first shop. Grant the same item
	# directly to keep the regression independent of new loot tables.
	var a:=Run.new("SIM6")
	check(a.start(0) and a.roll(false,[0,1,2,3,4]) and a.bank() and a.advance(),"reach shop")
	check(a.s.phase=="shop" and Run.M.give(a.s,58,8),"Twins equipped")
	var b:=Run.new("",0,a.s.duplicate(true))
	check(Run.M.move(b.s,58) and a.advance() and b.advance(),"reserve before map")
	var streams:Dictionary=a.s.streams.duplicate()
	var node:Dictionary=a.s.map[1][1]
	var base:=R.target(b.s,node,2)
	var full:=R.target(a.s,node,2)
	check(base==300 and full==450,"SIM6 reference targets")
	var old:Dictionary=b.s.adaptation.duplicate()
	old.erase("active")
	old.erase("chips")
	check(Run.M.move(b.s,58) and R.target(b.s,node,2)==full,"return from reserve updates map")
	check(a.s.adaptation==b.s.adaptation and b.s.streams==streams,"equal builds and streams")
	var saved:=b.s.duplicate(true)
	saved.adaptation=old
	var legacy:=Run.new("",0,saved)
	check(legacy.s.adaptation==a.s.adaptation and saved.streams==streams,"stale 0.24 map migrated")
	b.s.reserve.append(17)
	check(Run.M.move(b.s,58,false,17) and R.target(b.s,node,2)==base,"drag to reserve")
	check(Run.M.move(b.s,58,false,17) and R.target(b.s,node,2)==full,"drag back")
	check(Run.M.move(b.s,58,true) and R.target(b.s,node,2)==base,"sale updates map")
	check(b.s.streams==streams and b.s.stats.rolls==1,"inventory actions never roll")
	b.s.uses.append([5,0])
	check(b.use_item(0,0,0,1,0) and b.s.adaptation.power==b.estimate_power(),"upgrade on map")
	var stale:=Run.new("",0,a.s.duplicate(true))
	stale.s.active.clear()
	check(stale.start(1) and stale.s.target==base,"last check on entry")
	check(a.start(1) and a.s.target==full,"fight honours shown health")
	var locked:=a.s.duplicate(true)
	locked.adaptation.erase("active")
	var fight:=Run.new("",0,locked.duplicate(true))
	check(fight.s==locked and not Run.M.move(fight.s,58),"legacy fight remains frozen")
	fight.s.uses.append([5,0])
	check(fight.use_item(0,0,0,1,0) and fight.s.adaptation==locked.adaptation and fight.s.fight.hp==locked.fight.hp and fight.s.target==full,"in-fight upgrade preserves HP")
	return true

func progression()->bool:
	var r:=Run.new("PROGRESS")
	var s:=r.s
	for stage in range(1,6):
		var lane:=0
		for node in s.map[stage-1]:
			if node.type in ["fight","boss"] and R.accessible(s,node.lane):
				lane=node.lane
				break
		var hp:=R.target(s,s.map[stage-1][lane],stage)
		check(r.start(lane) and s.target==hp,"fight uses map value")
		if stage==5:break
		s.bank=s.target
		r.finish_attempt()
		while s.phase in ["reward","room","shop"]:
			if not r.advance():return false
		check(s.adaptation.stage==stage+1,"next map refreshes snapshot")
	check(s.target==765 and s.adaptation.factor==.85,"unupgraded build gets relief at boss")
	return true

func targets()->bool:
	var s:=Run.new("TARGET").s
	s.stage=5
	s.adaptation={"stage":5,"factor":1.25}
	var boss:Dictionary=s.map[4][0]
	check(R.target(s,boss,5)==1125,"boss")
	check(R.target(s,R.rival(boss),5)==1260,"rival")
	var hidden:=boss.duplicate()
	hidden.hidden=true
	check(R.target(s,hidden,5)==1350,"secret boss")
	var elite:Dictionary=s.map[1][0].duplicate()
	elite.challenge=0
	s.adaptation.stage=2
	s.stage=2
	check(R.target(s,elite,2)==floor(300*1.15*1.12*1.25),"elite scales once before rounding")
	return true

func _initialize()->void:
	for test in [formula,probe,stages,loadout,progression,targets]:
		check(test.call()==true,"test completed")
	print("Scaling ",checks," checks, ",bad," failures")
	quit(int(bad>0))
