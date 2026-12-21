extends "res://tests/v16.gd"

const Heat=preload("res://scripts/core/heat26.gd")
const ONES=[0,0,0,0,0]

func _initialize()->void:
	catalogue()
	effect_caps()
	heat_bonus()
	extensions()
	print("Relics26 ",checks," checks, ",bad," failures")
	quit(int(bad>0))

func catalogue()->void:
	var s:=store().s
	var excluded:=range(1,139)
	for i in 6:
		var id:=M.pick(s,"r",excluded,false,"shop")
		expect(id in range(139,145) and id not in excluded,"available heat relic")
		if not id:return
		excluded.append(id)
		var key:="r"+str(id)
		var item:Dictionary=Run.D.items[key]
		for lang in 2:
			expect(item.name[lang] and item.desc[lang] and item.example[lang],"journal "+key)
		expect(load("res://assets/icons/"+key+".svg")!=null,"icon "+key)
		var r:=store()
		r.s.goods[0].kind="r"
		r.s.goods[0].id=id
		expect(M.buy(r.s,0) and id in r.s.active and id in r.s.owned,"buy "+key)
		expect(M.give(r.s,id) and r.s.ranks[id]==2,"rank "+key)

func effect_caps()->void:
	# Check the trace for both regular and fused fire dice. The same counters
	# must remain available to linear effects at their full values.
	for fused in [false,true]:
		var r:=game(20,"boss",[38,40,46,15,23])
		if fused:r.s.dice[0].fused=23
		r.s.dice[0].trait_id=11 if fused else 23
		expect(r.roll(false,ONES),"first throw")
		for i in [0,1,2,3,4,5,6,7,50]:
			r.s.series=i
			r.s.hot=i
			var snapshot:=r.s.duplicate(true)
			r.recalc()
			var effects:={}
			for e in r.preview.log:
				if e[1]==2:effects[e[0]]=effects.get(e[0],1.)*e[2]
				elif e[1]==1:effects[e[0]]=e[2]
			expect(snapshot==r.s,"preview stays pure")
			expect(is_equal_approx(effects.get("r38",1.),pow(1.25,mini(6,i))),"coil cap")
			expect(is_equal_approx(effects.get("r40",1.),pow(1.5,mini(4,i))),"reactor cap")
			expect(is_equal_approx(effects.get("r46",1.),pow(2.,mini(3,i))),"engine cap")
			expect(is_equal_approx(effects.get("m23",1.),2.*pow(1.15,mini(5,i))),"fire cap")
			expect(effects.get("r15",0)==i and effects.get("r23",0)==5*i,"linear bonuses unaffected")

func heat_bonus()->void:
	var r:=game(20,"boss",[139,140,141,143])
	expect(r.roll(false,ONES) and not has(r,"r143"),"no opening heat")
	for i in range(1,11):
		expect(r.roll(true,ONES),"hot roll "+str(i))
		expect(Heat.value(r.s)==i and Heat.limit(r.s)==10,"radiator")
		expect(has(r,"r141")== (i==10),"red zone threshold")
		var boosted:float=r.preview.mult
		r.s.muted=143
		r.recalc()
		expect(not has(r,"r143") and is_equal_approx(boosted,r.preview.mult*(1.+i*.2)),"core stacks")
		r.s.muted=0
		r.recalc()
	expect(not r.can_roll(true) and r.cool26() and not r.cool26(),"single cooling charge")
	expect(r.s.series==10 and Heat.value(r.s)==7 and not has(r,"r141"),"cooling retains streak")
	r.s.muted=139
	r.recalc()
	expect(Heat.limit(r.s)==8 and r.roll(true,ONES) and has(r,"r141"),"muted radiator")
	r.s.muted=141
	r.recalc()
	expect(not has(r,"r141"),"muted red zone")

func extensions()->void:
	var r:=game(20,"boss",[141,142,144])
	expect(r.roll(false,ONES) and not r.extend26(),"no early overload")
	for i in 8:expect(r.roll(true,ONES),"heat build")
	expect(Heat.limit(r.s)==9 and r.s.fight.valve_used26 and not has(r,"r141"),"valve")
	expect(r.roll(true,ONES) and has(r,"r141"),"new limit")
	var attempts:int=r.s.tries
	expect(r.extend26() and r.s.tries==attempts-1 and not has(r,"r141"),"paid extension")
	expect(r.roll(true,ONES) and has(r,"r141") and not r.extend26(),"single overload")
	r.bust()
	expect(Heat.limit(r.s)==8 and not Heat.value(r.s),"reset after bust")
	expect(r.roll(false,ONES),"next attempt")
	for i in 8:expect(r.roll(true,ONES),"second heat build")
	expect(not r.can_roll(true) and has(r,"r141"),"spent valve")
