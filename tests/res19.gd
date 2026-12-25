extends "res://tests/v14.gd"

const Res=Run.S.Res19
const FIVE=[1,1,1,1,1]

func setup(trait_id:int,count:int,faces:Array=FIVE)->Run:
	var r:=game(20,"boss")
	r.s.rule=0
	for i in count:r.s.dice[i].trait_id=trait_id
	expect(r.roll(false,faces),"first roll")
	return r

func shield()->void:
	for count in range(2,6):
		var r:=setup(8,count)
		r.s.fight.block=100.
		var before:=r.s.duplicate(true)
		var hit:=r.forecast()
		var raw:=r.total()
		var blocked:=0 if count==5 else (70 if count>=3 else 100)
		expect(hit.damage==raw-blocked,"metal damage "+str(count))
		expect(hit.pierce==(count==5),"metal full pierce")
		expect(r.s==before,"shield forecast pure")
		r.s.stats.trophies=[74]
		hit=r.forecast()
		expect(hit.damage==raw-floor(blocked*.5),"half barrier then metal")
		expect(hit.cracked==(count<5),"do not consume trophy on pierce")
		expect(r.bank() and r.s.bank==hit.bank,"metal forecast equals result")

func gems()->void:
	for count in range(2,6):
		var r:=setup(12,count)
		var factor:=2. if count==5 else (1.25 if count>=3 else 1.)
		expect(r.preview.base==210.*factor,"gem base "+str(count))
		expect(r.preview.score==floor(210.*factor*12.*Run.S.resonance_factor(count)+.0000001),"gem score")
		r.s.rule=7
		r.recalc()
		expect(r.preview.base==210. and not r.preview.has("resonance"),"disabled gems")
	var r:=setup(12,5,[1,1,2,3,5])
	expect(r.preview.base==14. and r.preview.resonance.count==2,"off-hand gems excluded")
	r.s.dice[2].etch[2]=5
	r.recalc()
	expect(r.preview.base==46.*1.25 and r.preview.resonance.count==3,"wild gem triple")

func check_cosmic(logs:Array,material:String,factor:float,count:int)->void:
	var seen:=0
	var product:=1.0
	for row in logs:
		if row[0]!=material or row[1]!=2:continue
		expect(is_equal_approx(row[2],pow(factor,pow(.5,seen))),material+" reduced activation "+str(seen))
		product*=row[2]
		seen+=1
	expect(seen==count and product<factor*factor,material+" bounded stack")

func cosmos()->void:
	for count in range(2,6):
		var r:=setup(25,count)
		r.s.dice[0].growth=20
		r.s.dice[0].fused=1
		r.recalc()
		var repeats:=2 if count==5 else int(count>=3)
		expect(r.preview.base==210.+15.+20.*(1+int(repeats>0)),"repeat points once")
		check_cosmic(r.preview.log,"m25",2.,count+repeats)
		expect(r.preview.log.count(["m1",0,15.])==1,"fused effect not repeated")
		expect(r.bank() and r.s.dice[0].growth==30,"grow once")
	var r:=setup(21,3)
	r.s.dice[1].trait_id=24
	r.s.dice[2].trait_id=25
	r.s.levels[8]=2
	r.recalc()
	check_cosmic(r.preview.log,"m21",1.25,2)
	expect(r.preview.log.count(["m24",2,pow(1.5,4)])==1,"other properties once")
	r.s.rule=7
	r.recalc()
	expect(r.preview.log.is_empty(),"silence suppresses repeats")
	r=setup(21,5)
	r.s.levels[8]=9
	r.recalc()
	check_cosmic(r.preview.log,"m21",pow(1.25,8),7)
	r.s.dice[1].trait_id=24
	r.s.dice[2].trait_id=25
	r.recalc()
	check_cosmic(r.preview.log,"m21",pow(1.25,8),4)
	check_cosmic(r.preview.log,"m24",pow(1.5,4),2)
	check_cosmic(r.preview.log,"m25",2.,1)

func craft()->void:
	for count in range(2,6):
		var r:=setup(1,count)
		var before:=r.s.duplicate(true)
		for i in 8:
			r.recalc()
			r.forecast()
			expect(r.s==before,"no random upgrade in preview")
		var restored:=restore(r)
		expect(r.bank() and not r.bank() and restored.bank(),"one settlement")
		expect(restored.s==r.s,"craft reproducible after restore")
		expect(r.s.chips==before.chips+int(count>=3),"craft chips")
		var upgrades:=0
		for d in r.s.dice:
			for bonus in d.bonus:
				if bonus:
					expect(bonus==30,"upgrade amount")
					upgrades+=1
		expect(upgrades==int(count==5),"single random face")
		expect(r.s.streams.dice==before.streams.dice,"no dice stream consumed")
		expect((r.s.streams.items!=before.streams.items)==(count==5),"draw only on five")
	var r:=setup(1,5)
	var before:=r.s.duplicate(true)
	expect(r.roll(true,[1,1,2,3,5]),"hot transfer")
	expect(r.s.chips==before.chips and r.s.dice==before.dice,"no payout for hot")
	expect(r.bank() and r.s.chips==before.chips,"only final hand settles")

func energy()->void:
	for count in range(2,6):
		var r:=setup(10,count)
		expect(Res.protected_roll(r.s,r.preview)==(count==5),"charge threshold")
		expect(r.roll(true,[1,1,2,3,5]),"hot energy")
		var bonus:=3 if count>=3 else 0
		expect(is_equal_approx(r.preview.mult,(1+1+2+bonus)*1.15),"next hand bonus")
		r=restore(r)
		expect(r.preview.log.count(["z4",1,3])==int(count>=3),"retained boost")
		expect(r.toggle(0) and r.roll(false,[1,1,2,3,5]),"next normal reroll")
		expect(not r.s.fight.has("energy_bonus"),"expires on next roll")
	for hot in [false,true]:
		var r:=setup(10,5)
		if hot:
			r.s.rule=1
			r.recalc()
		else:
			for i in 3:expect(r.toggle(i),"keep triple")
		var before:=r.s.duplicate(true)
		var hand:=r.preview.duplicate(true)
		var miss:=[0,1,2,3,5] if hot else [1,1,1,2,3]
		expect(r.roll(hot,miss) and r.last.get("event")=="rescue","refund energy")
		expect(r.s.tries==before.tries and r.s.bolts==before.bolts,"no penalty")
		expect(r.s.temp==before.temp and r.s.involved==before.involved,"rollback hot transfer")
		expect(r.s.fight.turn==before.fight.turn and r.s.stats.rolls==before.stats.rolls+1,"turn saved")
		expect(r.preview==hand and r.s.held==before.held and r.s.locked==before.locked,"hand restored")
		r=restore(r)
		expect(not Res.protected_roll(r.s,r.preview),"charge spent on load")
		expect(r.roll(hot,miss) and r.last.get("event")=="bust","second miss real")
		expect(r.s.tries==before.tries-1 and r.s.bolts==before.bolts+1,"penalty once")
		expect(r.roll(false,FIVE) and not Res.protected_roll(r.s,r.preview),"once per combat")

func boundaries()->void:
	# Force a miss with live dice draws. The rescue must not rewind the seed.
	var r:=setup(10,5)
	for i in 3:expect(r.toggle(i),"keep energy triple")
	r.s.dice[3].faces.fill(3)
	r.s.dice[4].faces.fill(4)
	r.s.dice[3].etch.fill(8)
	var before:=r.s.duplicate(true)
	var control:=before.duplicate(true)
	for i in 2:Run.D.rand(control,"dice",6)
	expect(r.roll() and r.last.get("event")=="rescue","live rescue")
	expect(r.s.streams==control.streams and r.s.streams!=before.streams,"next roll gets fresh draws")
	expect(r.s.dice==before.dice,"do not farm failed etching upgrades")
	# The triple insurance restores its old hand and must not invent an energy boost.
	r=setup(10,3,[1,1,1,2,3])
	r.s.path[4]=1
	r.recalc()
	var original:=r.preview.duplicate(true)
	for i in 3:r.toggle(i)
	expect(r.roll(false,[1,1,1,2,3]) and r.s.rescued,"triple insurance")
	expect(r.preview==original and not r.s.fight.has("energy_bonus"),"energy only on success")
	# A powered hand can unlock shield bypass without spending in preview.
	r=setup(8,5,[1,1,1,1,2])
	r.s.fight.block=100.
	before=r.s.duplicate(true)
	var option:=r.power_preview(2,4)
	expect(not option.is_empty() and option.hit.pierce and r.s==before,"powered fifth metal preview")
	expect(r.power(2,4) and r.forecast()==option.hit,"powered metal commit")
	# Repeating five cosmic modifiers at a late level stays finite.
	r=setup(24,5)
	r.s.streak=1e15
	r.recalc()
	expect(is_finite(r.preview.score) and r.preview.score>1e15,"large cosmic score")
	check_cosmic(r.preview.log,"m24",pow(1.5,4),7)
	# No payout, boost or protection while modifications are disabled.
	for mod in [1,8,12,10,25]:
		r=setup(mod,5)
		r.s.rule=7
		r.recalc()
		expect(not Res.prepare(r.s,r.preview) and not r.forecast().pierce,"suppressed tier "+str(mod))
		before=r.s.duplicate(true)
		expect(r.bank() and r.s.chips==before.chips and r.s.dice==before.dice,"no disabled upgrades")

func _initialize()->void:
	Save.prefix="user://qa19_materials_"
	shield()
	gems()
	cosmos()
	craft()
	energy()
	boundaries()
	print("Res19 ",checks," checks, ",bad," failures")
	quit(int(bad>0))
