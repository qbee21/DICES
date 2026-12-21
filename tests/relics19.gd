extends "res://tests/v16.gd"

func relics()->void:
	var names:=[[],[]]
	for i in range(114,139):
		var key:="r"+str(i)
		var d:Dictionary=Run.D.items[key]
		expect(load("res://assets/icons/"+key+".svg")!=null,"icon "+key)
		for j in 2:
			expect(d.name[j] and d.desc[j] and d.example[j] and d.name[j] not in names[j],"translations "+key)
			names[j].append(d.name[j])
		var r:=store()
		expect(M.give(r.s,i,5) and M.give(r.s,i,5) and r.s.ranks[i]==2,"rank "+key)
	var s:=store().s
	var exclude:=[]
	for i in range(1,114):exclude.append(i)
	exclude.append_array(range(139,Run.Builds.LAST+1))
	for i in 25:
		var id:=M.pick(s,"r",exclude,false,"shop")
		expect(id in range(114,139) and id not in exclude,"available "+str(i))
		exclude.append(id)
	expect(M.pick(s,"r",exclude,false,"shop")==0,"exhaustion")

func check_sets()->void:
	var materials:=[[3,8,6,0,0],[0,0,0,0,0],[5,8,7,23,21],[14,8,0,0,0],[1,2,0,0,0],
		[7,12,0,0,0],[10,11,0,0,0],[21,24,25,0,0],[3,6,8,0,0],[2,3,7,11,25]]
	var rolls:=[[1,1,5,2,3],[1,1,5,2,3],[0,1,2,3,4],[1,1,5,2,3],[1,1,5,2,3],
		[0,1,2,3,4],[1,1,5,2,3],[1,1,1,2,3],[1,1,1,2,3],[0,1,2,3,4]]
	var bonuses:=[7,45,20,35,1.6,50,18,9,75,1.4]
	for j in 10:
		var pair:Array=Run.K.SETS[20+j].duplicate()
		var key:="y"+str(21+j)
		expect(load("res://assets/icons/"+key+".svg")!=null and Run.D.items[key].desc.size()==2,"synergy icon and desc")
		var r:=game(20,"boss",pair)
		var s:=r.s
		expect(r.roll(false,rolls[j]),"roll "+key)
		s.tries=1
		s.chips=3
		s.series=6
		s.hot=4
		for i in 5:s.dice[i].trait_id=materials[j][i]
		s.dice[0].etch[s.faces[0]]=1
		var copy:=s.duplicate(true)
		r.recalc()
		expect(s==copy and 21+j in s.synergies and has(r,key),"synergy "+key)
		for entry in r.preview.log:
			if entry[0]==key:expect(is_equal_approx(entry[2],bonuses[j]),"value "+key)
			if entry[0]=="r116":expect(is_equal_approx(entry[2],pow(1.4,5)),"series cap")
		for rid in pair:
			if rid not in [114,117,133]:expect(has(r,"r"+str(rid)),"proc "+str(rid))
			s.muted=rid
			r.recalc()
			expect(not has(r,key) and not has(r,"r"+str(rid)),"muted "+str(rid))
			s.muted=0
			r.recalc()
		s.rule=7
		r.recalc()
		if j not in [1,3]:expect(not has(r,key),"materials disabled "+key)

func others()->void:
	var r:=game(20,"boss",[134,135,136,137,138,133])
	for i in 5:r.s.dice[i].trait_id=[8,8,7,12,0][i]
	r.s.dice[0].fused=10
	r.roll(false,[0,1,2,3,4])
	for i in range(134,139):expect(has(r,"r"+str(i)),"single "+str(i))
	expect(not has(r,"r133"),"two families")
	r.s.dice[4].trait_id=23
	r.recalc()
	expect(has(r,"r133") and not has(r,"r134") and not has(r,"r137"),"three families")
	r=game(20,"boss",[120,121])
	r.roll(false,[1,1,5,2,3])
	var forecast:=r.forecast()
	expect(r.bank() and r.last.attack==forecast and r.s.round_hands[2]==1,"one pair, one hit")
	r.roll(false,[1,1,5,2,3])
	expect(not has(r,"r120") and not has(r,"y24"),"spent")
	r=game(20,"boss",[114])
	r.s.dice[0].trait_id=3
	r.s.dice[1].trait_id=6
	var changes:=0
	for i in 100:
		r.s.values=[2,4,5,6,3]
		r.s.faces=[1,3,4,5,2]
		Run.K.after_roll(r.s,false,false)
		changes+=int(r.s.values[1]==2)
		expect(r.s.faces==[1,3,4,5,2] and r.s.values[0]==2,"physical sides unchanged")
		r.s.values[1]=4
		Run.K.after_roll(r.s,true,false)
		expect(r.s.values[1]==4,"no forced reroll")
	expect(changes>25 and changes<75,"magnet sample")
	r.s.rule=7
	var streams:Dictionary=r.s.streams.duplicate()
	Run.K.after_roll(r.s,false,false)
	expect(streams==r.s.streams,"disabled field")
	r=game(20,"boss",[115])
	r.roll(false,[1,1,5,2,3])
	expect(r.preview.base==62 and r.preview.id==2,"six outside pair")
	r.s.active.append(100)
	r.s.values=[1,1,6,3,4]
	r.recalc()
	var hand:Dictionary=r.preview.duplicate(true)
	r.recalc()
	expect(hand==r.preview,"flexible candidate stability")

func shop()->void:
	for path in 3:
		var s:=store([117]).s
		s.stage=2
		s.stats.path_shop=2
		M.generate(s)
		expect(M.refresh(s,true) and M.refresh_price(s)>0,"refresh")
		for g in s.goods:expect(g.price==0 and g.ticket>0,"all first tickets free")
		var copy:=s.duplicate(true)
		var orders:=M.order_board(s)
		expect(orders[0].price==0 and M.path_price(s,63)==0 and not M.buy(s,-1) and s==copy,"pure preview")
		match path:
			0:expect(M.buy(s,0) and not M.buy(s,0),"one direct")
			1:expect(M.order(s,0,orders[0].id),"one order")
			2:expect(M.buy_path(s,63),"one style")
		expect(s.chips==99 and not M.skipping(s) and s.stats.buys==1,"one free purchase")
		for g in s.goods:
			if not g.sold:expect(g.price==g.ticket+3,"surcharge")
		expect(Save.save("coin.dat",s) and Save.read("coin.dat")==s,"save shelf")
		M.refresh(s,true)
		var price:int=s.goods[2].price
		expect(price==s.goods[2].ticket+3 and M.buy(s,2) and s.chips==99-price,"refresh preserves markup")
		M.generate(s,"treasury")
		expect(s.goods[0].price==0 and not s.counterfeit,"free treasure unaffected")
	for ext in ["",".bak"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(Save.prefix+"coin.dat"+ext))

func _initialize()->void:
	Save.prefix="user://qa19_relics_"
	relics()
	check_sets()
	others()
	shop()
	print("Relics19 ",checks," checks, ",bad," failures")
	quit(int(bad>0))
