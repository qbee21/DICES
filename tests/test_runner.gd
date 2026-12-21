extends SceneTree
const Run=preload("res://scripts/core/run.gd")
const S=preload("res://scripts/core/scoring.gd")
const M=preload("res://scripts/core/market.gd")
const D=preload("res://scripts/core/data.gd")
const P=preload("res://scripts/core/numbers.gd")
const Save=preload("res://scripts/core/storage.gd")
var passed:=0
var failed:=0
func check(actual,expected,label:String) -> void:
	if actual==expected: passed+=1
	else:
		failed+=1
		if failed<15: print("FAIL ",label," got ",actual," expected ",expected)

func _initialize() -> void:
	for t in ["combinations","turns","traits","relics","economy","challenges","persistence","campaign","consumables","edge_cases"]:
		if call(t)!=true: check(false,true,t)
	if "--fail" in OS.get_cmdline_user_args(): check(0,1,"failure control")
	print(passed," passed / ",failed," failed")
	quit(int(failed>0))

func game(ids:Array=[],rule:int=0) -> Run:
	var r:=Run.new("TEST")
	r.s.active=ids
	r.s.map[0][0].challenge=rule
	r.start(0)
	r.s.target=1e9
	return r

func force(r:Run,values:Array,hot:bool=false) -> bool:
	return r.roll(hot,values.map(func(v):return v-1))

func independent(values:Array) -> int:
	var groups:=[0,0,0,0,0,0]
	var best:=0
	var pairs:=[]
	for v in values: groups[v-1]+=1
	for v in range(1,7):
		match groups[v-1]:
			5: return (int({1:1000,6:250}.get(v,200))+v*5)*12
			4: return (100+v*4)*8
			3:
				if 2 in groups: return (80+3*v+2*(groups.find(2)+1))*6
				return (40+v*3)*3
			2: pairs.append(v)
			1:
				if v==1: best=11
				if v==5: best=maxi(best,10)
	if pairs.size()==2: return (25+2*pairs[0]+2*pairs[1])*2
	if pairs.size()==1: return 10+2*pairs[0]
	if groups[5]==0: return 450
	if groups[0]==0: return 475
	return best

func combinations() -> bool:
	var r:=game()
	r.s.faces=[0,0,0,0,0]
	for k in 7776:
		var v:=[k%6,int(k/6.0)%6,int(k/36.0)%6,int(k/216.0)%6,int(k/1296.0)]
		r.s.values=v.map(func(x):return x+1)
		var result:=S.evaluate(r.s)
		check(result.score,independent(r.s.values),"roll "+str(r.s.values))
		if result.id==8: check(result.mult,12,"five")
	r.s.levels[2]=30
	r.s.values=[1,1,1,6,6]
	r.s.dice[4].bonus[0]=100
	var snap:=var_to_bytes(r.s)
	check(S.evaluate(r.s).mask,24,"strongest subset")
	check(var_to_bytes(r.s),snap,"pure preview")
	check(P.fmt(P.power(2,4000)).contains("e+1204"),true,"large numbers")
	return true

func turns() -> bool:
	var r:=game()
	force(r,[6,6,3,2,1])
	r.toggle(0)
	r.toggle(1)
	force(r,[1,1,5,3,2])
	check(r.s.series,1,"new five saves roll")
	check(r.toggle(0),false,"immutable lock")
	r.s.bank=10000.0
	r.s.bolts=2
	force(r,[1,1,2,3,4])
	check([r.s.bank,r.s.bolts,r.s.tries],[7000.0,0,2],"third bust")
	force(r,[1,2,3,4,5])
	force(r,[1,1,1,2,2],true)
	check([r.s.temp,r.s.hot,r.total()],[450.0,1,1059.0],"hot dice")
	r.toggle(0)
	r.toggle(1)
	force(r,[1,1,2,3,4])
	check([r.s.temp,r.s.tries,r.s.series],[0.0,1,0],"hot burned")
	r.s.target=7100.0
	force(r,[6,6,6,6,6])
	r.bank()
	check(r.s.phase,"reward","last try")
	check(r.bank(),false,"double bank")
	r.advance()
	r.advance()
	r.start(0)
	check(r.s.bolts,1,"carry busts")
	r.s.dice[0].faces.fill(1)
	for i in 12: check(D.face(r.s,0,D.rand(r.s,"dice",6)),1,"custom die")
	return true

func traits() -> bool:
	# Hand 1,1,1,1,1 gives 1005 x12, two rerolls with no streak.
	var expected:=[1020*12,1005*13,1010*12,1005*12,1005*14,1005*12,1025*12,1035*12,12060,1005*16,1005*16,12060,12060,1015*12,1005*18,12060,1005*24,1105*12,1006*12,1005*24,12060,18090,31898,61053,24120]
	for id in range(1,26):
		var r:=game()
		r.s.dice[0].trait_id=id
		r.s.series=2
		force(r,[1,1,1,1,1])
		check(r.preview.score,expected[id-1],"trait "+str(id))
		if id in [9,16,25]:
			r.bank()
			force(r,[1,1,1,1,1])
			r.bank()
			check(r.s.chips,5+int(id==9)+2*int(id==16),"money")
			check(r.s.dice[0].growth,20*int(id==25),"growth")
	for data in [[4,[2,2,1,3,4],39],[6,[2,2,1,3,4],34],[12,[1,2,3,4,5],650],[13,[1,1,1,2,2],783],[21,[2,2,1,3,4],72]]:
		var r:=game()
		r.s.dice[0].trait_id=data[0]
		if data[0]==21: r.s.levels[2]=2
		force(r,data[1])
		check(r.preview.score,data[2],"special trait")
	return true

func relics() -> bool:
	var hands:=[[1,1,1,1,1],[2,2,3,4,5],[2,2,3,3,5],[3,3,3,2,4],[1,2,3,4,5],[1,1,1,2,2],[6,6,6,6,3]]
	var choices:={5:4,6:1,7:2,8:3,9:4,10:5,11:6,13:1,25:4,26:5,27:2,37:6}
	var expectations:={1:15075,2:12420,3:13260,4:22110,5:630,6:70,7:280,8:392,9:700,10:882,11:1632,12:13260,13:70,14:22110,15:14070,18:12780,21:18090,22:15300,23:22110,25:1350,26:783,27:105,28:12120,29:20100,30:20100,31:12660,32:12420,33:48600,35:12180,36:24120,37:1984,38:18843,40:27135,44:32562,45:36180,46:48240,47:12420,50:16884}
	for id in expectations:
		var r:=game([id])
		r.s.counter=2
		r.s.infinity=2
		r.s.series=2
		r.s.hot=2
		if id==30:r.s.tries=1
		if id in [22,32,47]:r.s.dice[0].trait_id=1
		# Microchip with five crafted dice gets ×2.5. Prism with three metals gets ×1.35.
		if id==33:
			for d in r.s.dice: d.trait_id=1
		if id==44:
			for i in 5: r.s.dice[i].trait_id=[4,6,9,12,13][i]
		force(r,hands[choices.get(id,0)])
		check(r.preview.score,expectations[id],"relic "+str(id))
	var x:=game([16,19,24,34,35,43,50])
	check(x.s.tries,4,"hourglass")
	x.s.route.kind=2
	x.s.target=1
	force(x,hands[0])
	x.bank()
	check([x.s.paid_out,x.s.counter,x.s.infinity],[33,1,1],"reward synergy")
	x=game([20,42,49])
	x.s.temp=400
	x.bust()
	check([x.s.tries,x.s.bolts,x.s.defer],[3,0,100.0],"first bust")
	x=game([39])
	x.s.bolts=2
	x.s.bank=100
	x.bust()
	check(x.s.bank,85,"policy")
	x=game([41])
	x.s.streak=5
	force(x,hands[0])
	x.bank()
	check(x.s.carry,2,"carry")
	x=game([2,3,21,32,47,50])
	x.s.dice[0].trait_id=1
	force(x,hands[0])
	x.s.active.reverse()
	check(S.evaluate(x.s),x.preview,"order")
	return true

func economy() -> bool:
	var r:=Run.new("economy")
	var s:=r.s
	check(s.map.size(),20,"map")
	for i in 20: check(s.map[i].size(),[3,4,3,4,1][i%5],"route count")
	s.route=s.map[0][0]
	s.chips=99
	M.generate(s)
	var g:Dictionary=s.goods[0]
	check(M.buy(s,0),true,"purchase")
	check(M.buy(s,0),false,"sold")
	check(M.move(s,g.id),true,"reserve")
	check(s.reserve,[g.id],"reserve list")
	M.move(s,g.id,true)
	check(s.chips,99-g.price+int(g.price/2.0),"sale")
	check(M.give(s,g.id),false,"unique")
	s.active=[17,48,1,2,3,4,5]
	check(M.capacity(s),7,"slots")
	M.refresh(s)
	check([s.chips,M.refresh_price(s)],[99-g.price+int(g.price/2.0),3],"coupon")
	check(M.move(s,48),true,"move pocket")
	check([s.active.size(),s.reserve.size()],[5,2],"overflow")
	return true

func challenges() -> bool:
	for i in range(1,11):
		var r:=game([2],i)
		r.s.dice[0].trait_id=1
		r.s.dice[0].faces[0]=2
		if i==1:
			force(r,[2,3,4,5,1])
			check(r.preview.valid & 16,16,"straight still scores")
			r.s.values=[1,2,3,4,6]
			check(S.evaluate(r.s).valid,0,"liar")
		if i==2:
			force(r,[2,2,3,3])
			check(r.preview.hot,true,"four hot")
		if i==3: check(r.s.bonus,true,"usurer")
		if i==4:
			force(r,[2,2,3,3,4])
			r.toggle(0)
			force(r,[2,2,3,3,4])
			check(r.s.streak,0,"greed")
		if i==5:
			r.s.bolts=2
			r.s.bank=100
			r.bust()
			check(r.s.bank,50,"judge")
		if i==6: check(D.relics(r.s),[],"muted")
		if i==7:
			force(r,[2,2,3,4,6])
			check(r.preview.base,44,"silence")
		if i==8: check(D.face(r.s,0,0)!=2,true,"chaos")
		if i==9:
			r.s.limit=2
			check(S.combo(r.s,2)[0],5,"limit")
		if i==10: check(r.s.tries,2,"countdown")
		if r.choosing(): r.bank()
		r.s.uses=[[7,3]]
		check(r.use_item(0),true,"cancel")
		check([r.s.muted,r.s.rule,D.face(r.s,0,0)],[0,0,2],"restore")
	return true

func persistence() -> bool:
	var r:=game()
	r.roll()
	var name:="qa-"+str(Time.get_ticks_usec())
	check(Save.save(name,r.s),true,"save")
	var x:=Run.new("",0,Save.read(name))
	check(x.preview,r.preview,"loaded")
	x.bank()
	r.bank()
	x.roll()
	r.roll()
	check(x.s,r.s,"determinism")
	check(Save.save(name,x.s),true,"overwrite")
	var f:=FileAccess.open("user://"+name,FileAccess.WRITE)
	f.store_string("damaged")
	f.close()
	check(Save.read(name).stats.rolls,1,"backup")
	for ext in ["",".bak"]: DirAccess.remove_absolute(ProjectSettings.globalize_path("user://"+name+ext))
	return true

func campaign() -> bool:
	var r:=Run.new("win")
	for d in r.s.dice:
		d.trait_id=24
		d.faces.fill(1)
	for stage in 20:
		var arrived:=false
		for i in r.s.map[stage].size():
			if r.s.map[stage][i].type in ["fight","boss","pack"] and r.start(i):
				arrived=true
				break
		check(arrived,true,"safe branch")
		r.roll()
		r.bank()
		check(r.s.phase,"reward" if stage<19 else "victory","stage win")
		if stage==19: r.advance()
		if Run.T.choices(r.s):check(r.take_trophy(0),true,"trophy")
		r.advance()
		while r.s.phase in ["room","shop"]:r.advance()
	check([r.s.stage,r.s.endless],[21,true],"endless")
	return true

func consumables() -> bool:
	for i in range(1,9):
		var r:=game([],10)
		var s:=r.s
		s.uses=[[i,3]]
		s.bolts=1
		if i==1:M.generate(s)
		check(r.use_item(0,0,1,1,4),true,"use "+str(i))
		check(s.uses,[],"consumed")
		match i:
			1:check([s.refresh,s.chips],[1,5],"free refresh")
			2:check(s.tries,3,"extra")
			3:check(s.bolts,0,"erase")
			4:check(s.dice[0].faces,[1,1,3,4,5,6],"edit")
			5:check(s.levels[4],2,"upgrade")
			6:check(s.cost[1],15,"value")
			7:check([s.rule,s.tries],[0,3],"remove challenge")
			8:
				r.bust()
				check([s.shield,s.tries],[false,2],"shield")
	var shop:=game()
	shop.s.uses=[[2,5]]
	M.generate(shop.s)
	check(shop.use_item(0,0,0,1,2,true),true,"sell consumable")
	check(shop.s.chips,7,"sale price")
	return true

func edge_cases() -> bool:
	var r:=game()
	var s:=r.s
	for i in 5:s.dice[i].faces.fill([2,3,4,6,1][i])
	check(Run.R.has_scoring_roll(s,2),false,"dead executioner")
	check(Run.R.has_scoring_roll(s,1),false,"dead liar")
	s.map[0][0].challenge=2
	Run.R.validate_stage(s)
	check(s.map[0][0].challenge,5,"challenge fallback")
	s.dice[0].faces.fill(1)
	s.dice[0].points=30
	s.dice[0].bonus[1]=7
	M.upgrade(s,"m",5,0,1,1,0,0)
	M.upgrade(s,"m",14,0,1,1,0,0)
	check([s.dice[0].faces[1],s.dice[0].bonus[1],s.dice[0].points],[1,7,30],"trait replacement")
	r=game()
	s=r.s
	for i in 5:s.dice[i].faces.fill(1)
	r.roll()
	for i in 8:
		if not r.roll(true):return false
	check([s.tries,s.hot,s.temp],[3,8,138690.0],"hot chain at heat limit")
	check(r.roll(true),false,"overheated hot dice")
	var snap:=var_to_bytes(s.streams)
	S.evaluate(s)
	check(var_to_bytes(s.streams),snap,"no RNG used")
	check(P.add(P.power(2,4000),P.power(2,4000))>P.power(2,4000),true,"big sum")
	check(P.fmt(P.mul(P.power(2,4000),P.power(2,4000))).contains("e+2408"),true,"big product")
	var r2:=game()
	r2.s.tries=1
	r2.bust()
	check(r2.s.phase,"lost","bust loss")
	r2=game()
	r2.s.phase="shop"
	r2.s.goods=[{"kind":"bag","price":3,"id":0,"choices":[1,2,3],"sold":false},{"kind":"kit","price":2,"id":0,"choices":[7,8,9],"sold":false}]
	check(M.buy(r2.s,0,0,0,1,2,1),true,"bag")
	check(M.buy(r2.s,1,3,0,1,2,2),true,"kit")
	check([r2.s.active,r2.s.dice[3].trait_id,r2.s.chips],[[2],9,0],"selected item")
	return true
