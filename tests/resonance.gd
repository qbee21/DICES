extends "res://tests/v14.gd"

const Scoring18=Run.S
const FACES=[0,0,0,0,0]

func equipped(traits:Array, relics:Array=[]) -> Run:
	var r:=game(20,"boss",relics)
	for i in traits.size():
		if traits[i]:expect(M.upgrade(r.s,"m",traits[i],i,0,1,0,0),"install trait")
	return r

func examples() -> void:
	for count in range(6):
		var mods:=[]
		for j in count:mods.append(1)
		var r:=equipped(mods)
		expect(r.roll(false,FACES),"roll")
		var factor:float=[1.,1.,1.15,1.35,1.75,2.5][count]
		var expected:float=floor((1005.+15.*count)*12.*factor+.0000001)
		expect(r.preview.score==expected,"score, tier %s"%count)
		var detail:Dictionary=r.preview.get("resonance",{})
		if count>=2:
			expect(detail=={"family":1,"count":count,"mask":(1<<count)-1,"factor":factor},"display, tier %s"%count)
			expect(r.preview.log.count(["z1",2,factor])==1,"one trace")
		else:expect(not detail,"no passive bonus")
		r.s.rule=7
		r.recalc()
		expect(r.preview.score==12060 and not r.preview.get("resonance",{}),"traits disabled")

func distinct_families()->void:
	var groups:=[[],[1,2,5],[3,4,6,8,9,14,16,17],[7,12,13,15,22],[10,11,18,19,20,23],[21,24,25]]
	for i in [0,-1,26]:expect(Scoring18.family(i)==0,"plain and invalid IDs")
	for size in 6:
		expect(Scoring18.resonance_factor(size)==[1.,1.,1.15,1.35,1.75,2.5][size],"tier lookup")
	for a in range(1,groups.size()):
		for mod in groups[a]:
			expect(Scoring18.family(mod)==a,"material %s"%mod)
			for b in range(1,groups.size()):
				for other in groups[b]:
					var trial:=equipped([mod,other])
					trial.roll(false,[1,1,2,3,5])
					var detail:Dictionary=trial.preview.get("resonance",{})
					expect(detail.is_empty()==(a!=b),"match %d and %d"%[mod,other])
					if detail:expect(detail.family==a and detail.mask==3 and detail.count==2,"pair membership")
	var r:=equipped([1,4,7,10,21])
	r.roll(false,FACES)
	expect(not r.preview.get("resonance",{}),"all distinct")
	r=equipped([22,4,3,7,1])
	r.roll(false,FACES)
	expect(r.preview.resonance=={"family":3,"mask":9,"factor":1.15,"count":2},"slot tie")
	expect(r.preview.log.count(["z3",2,1.15])==1 and not ["z2",2,1.15] in r.preview.log,"never multiply allied groups")
	r=equipped([22,4,3,7,6])
	r.roll(false,FACES)
	expect(r.preview.resonance=={"family":2,"mask":22,"factor":1.35,"count":3},"triple beats pair")
	r=equipped([1,6])
	r.s.dice[0].fused=4
	r.s.dice[1].fused=3
	r.roll(false,[1,1,2,3,5])
	expect(not r.preview.get("resonance",{}),"fused layers do not supply a family")
	expect(["m4",0,25.] in r.preview.log,"secondary effects preserved")
	r=equipped([0,0,2,5,0])
	r.roll(false,[1,1,2,3,5])
	expect(not r.preview.get("resonance",{}),"off-hand bodies ignored")
	r=equipped([2,5,1,2,2])
	r.s.rule=2
	r.roll(false,FACES)
	expect(r.preview.resonance.count==4 and r.preview.resonance.mask==15,"four dice")
	r=equipped([3,8,4,16,9])
	r.s.dice[0].etch[3]=5
	r.roll(false,[3,1,1,1,1])
	expect(r.preview.resolved==[2,2,2,2,2] and r.preview.resonance.mask==31,"wildcard")

func integration()->void:
	var r:=equipped([9,16])
	r.s.dice[2].points=6
	r.roll(false,[1,1,0,2,3])
	# Pair 14 × 1.15 < single 17. At 15 points the single loses only because of resonance.
	expect(r.preview.id==0 and not r.preview.get("resonance",{}),"single can beat weak resonance")
	r.s.dice[2].points=4
	r.recalc()
	expect(r.preview.id==2 and r.preview.score==16 and r.preview.mask==3,"resonance changes best hand")
	var before:=r.s.duplicate(true)
	var control:=Run.new("",0,r.s.duplicate(true))
	for i in 12:
		r.recalc()
		r.exchange_preview(i%5)
		expect(r.forecast()==control.forecast() and before==r.s,"forecast pure")
	r=restore(r)
	expect(r.preview==control.preview,"preview on load")
	for trial in [r,control]:
		expect(trial.bank() and not trial.bank(),"one strike")
		expect(trial.roll(),"real next roll")
	expect(r.s==control.s,"generator equivalence")
	r=equipped([1,2])
	r.roll(false,FACES)
	var first:float=r.preview.score
	expect(r.roll(true,[1,1,2,3,5]) and r.s.temp==first,"hot transfer")
	var hand:float=r.preview.score
	expect(r.total()==first+hand,"hot totals not multiplied twice")
	var bank:float=r.forecast().bank
	expect(r.bank() and r.s.bank==bank,"one paid score")
	r=equipped([1,1,1,1,1])
	r.s.streak=1e15
	r.roll(false,FACES)
	expect(is_finite(r.preview.score) and r.preview.score>1e15,"large scores")

func kit_policy()->void:
	var bot:=preload("res://tools/strategy.gd").new()
	var kit:={"kind":"kit","id":0,"choices":[6,22,18]}
	var r:=equipped([3,5,7,8])
	var before:=r.s.duplicate(true)
	bot.material_policy=1
	expect(bot.choose_material(r.s.dice,kit)==Vector2i(4,0),"kit joins metal pair")
	bot.material_policy=-1
	expect(bot.choose_material(r.s.dice,kit)==Vector2i(4,2),"kit prefers unused family")
	expect(before==r.s,"kit scan is read-only")
	r=equipped([3,5,7,8,2])
	var offer:={"kind":"m","id":6}
	bot.material_policy=1
	expect(bot.choose_material(r.s.dice,offer)==Vector2i(2,0),"replace one-off gem")
	bot.material_policy=-1
	var replacement:=bot.choose_material(r.s.dice,{"kind":"m","id":24})
	expect(replacement==Vector2i(0,0),"break tie by first slot")

func _initialize()->void:
	Save.prefix="user://qa18_harmony_"
	examples()
	distinct_families()
	integration()
	kit_policy()
	print("Resonance ",checks," checks, ",bad," failures")
	quit(int(bad>0))
