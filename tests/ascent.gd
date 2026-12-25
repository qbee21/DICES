extends SceneTree

const Run=preload("res://scripts/core/run.gd")
const D=Run.D
const R=Run.R
const M=Run.M
const FIRST:=D.FIRST_ASCENT
const SECOND:=FIRST+1
const THIRD:=FIRST+2
const FIFTH:=FIRST+D.ASCENT_LEVELS-1
var checks:=0
var failures:=0

func expect(condition:bool,description:String)->void:
	checks+=1
	if not condition:
		failures+=1
		print("FAIL ",description)

func baseline()->void:
	for level in range(0,6):
		expect(D.ascent(level)==0,"legacy selection remains outside ascent")
	for level in range(FIRST,FIFTH+1):
		expect(D.ascent(level)==level-FIRST+1 and D.difficulty_index(level)==3,"new level maps to former IV")
	for mode in [0,2,3]:
		var legacy:=Run.new("ASCENT_BASE",3,{},0,mode)
		var ascent:=Run.new("ASCENT_BASE",FIRST,{},0,mode)
		expect(legacy.s.map==ascent.s.map and legacy.s.streams==ascent.s.streams,"first level keeps former IV generation")
		for stage in range(1,legacy.s.goal+1):
			for node in legacy.s.map[stage-1]:
				var old:=R.target(legacy.s,node,stage)
				var hp:=R.target(ascent.s,node,stage)
				expect(hp==old if stage<=5 or node.type=="cache" else hp>old,"growth starts in chapter two")
		for kind in D.balance.upgrades:
			expect(M.shop_price(ascent.s,kind)==M.shop_price(legacy.s,kind),"first level keeps former IV price")
		expect(ascent.start(0) and legacy.start(0),"both floors can start")
		expect(legacy.s.tries==ascent.s.tries and legacy.s.target==ascent.s.target,"first level keeps former IV attempts and health")
		var restored:=Run.new("",0,ascent.s.duplicate(true))
		expect(restored.s.diff==FIRST and restored.s.map==ascent.s.map and restored.s.streams==ascent.s.streams,"difficulty and routes survive reload")

func growth()->void:
	var s:=Run.new("ASCENT_GROWTH",FIRST).s
	var streams:Dictionary=s.streams.duplicate(true)
	var nodes:=[{"type":"fight","art":"brute21","kind":0,"challenge":0},
		{"type":"boss","art":"boss4","kind":0,"challenge":0},
		{"type":"fight","art":"mage21","kind":0,"challenge":0}]
	var rates:=[[1.65,1.8,2.,2.25,2.5],[1.6,1.7,1.85,2.,2.25],[1.55,1.6,1.7,1.85,2.]]
	for i in nodes.size():
		var node:Dictionary=nodes[i]
		expect(R.target(s,node,20)==[104759,95468,91116][i],"campaign endpoint")
		var previous:=R.growth(node,20)
		for stage in range(21,46):
			var current:=R.growth(node,stage)
			expect(is_equal_approx(current/previous,rates[i][floori((stage-21)/5.)]),"cumulative endless tier")
			previous=current
		var far:=R.target(s,node,10000)
		var later:=R.target(s,node,10001)
		expect(is_finite(later) and later>far,"endless stays finite")
		expect(is_equal_approx(R.P.exponent(later)-R.P.exponent(far),R.P.exponent(rates[i][-1])),"encoded endless rate")
	for art in ["chemist21","medics","necro21","warden14","moth14"]:
		expect(R.growth({"art":art,"type":"elite"},31)==R.growth(nodes[2],31),"control precedes tactical")
	expect(s.streams==streams,"growth previews leave generators unchanged")

func routes()->void:
	for seed in ["ASCENT_ROUTE_A","ASCENT_ROUTE_B","ASCENT_ROUTE_C"]:
		var lower:=Run.new(seed,FIRST).s
		var second:=Run.new(seed,SECOND).s
		var third:=Run.new(seed,THIRD).s
		expect(lower.map==second.map,"level two only changes health")
		var safe:=[0,1,2]
		var reachable:=[0,1,2]
		var chapter_elites:=0
		for row in lower.goal:
			var advanced:Array=third.map[row]
			var next_safe:=[]
			var next_reachable:=[]
			for slot in lower.map[row].size():
				var base:Dictionary=lower.map[row][slot]
				var node:Dictionary=advanced[slot]
				expect(base.exits==node.exits,"elite route keeps valid links")
				var base_hp:=R.target(lower,base,row+1)
				var second_hp:=R.target(second,base,row+1)
				expect(second_hp>base_hp if base.type=="fight" else second_hp==base_hp,"health change targets ordinary fights")
				if slot in reachable:
					next_reachable.append_array(node.exits)
				if slot in safe and not node.elite:
					next_safe.append_array(node.exits)
				if node.get("ascent_elite",false):
					chapter_elites+=1
					expect(slot in reachable and node.elite and node.challenge>0 and base.type=="pack","optional elite can be reached")
					expect(R.payout(third,node)>R.payout(second,base),"optional elite pays more")
			safe=next_safe
			reachable=next_reachable
			expect(not safe.is_empty(),"a route always continues without choosing an elite")
			if (row+1)%5==0:
				expect(chapter_elites==1,"one additional elite per full chapter")
				chapter_elites=0

func refreshes()->void:
	var fourth_run:=Run.new("ASCENT_SHOP",FIFTH-1)
	var fifth_run:=Run.new("ASCENT_SHOP",FIFTH)
	for run in [fourth_run,fifth_run]:
		expect(run.start(0),"shop fixture enters an ordinary fight")
		run.s.chips=99
		M.generate(run.s)
	var fourth:=fourth_run.s
	var fifth:=fifth_run.s
	expect(fourth.goods==fifth.goods,"fifth level preserves initial shop prices")
	expect(M.refresh_price(fifth)==M.refresh_price(fourth),"first refresh holds its price")
	for state in [fourth,fifth]:
		expect(M.refresh(state),"first refresh is available")
	expect(M.refresh_price(fifth)>M.refresh_price(fourth),"paid refreshes cost more after the first")
	var cost:=M.refresh_price(fifth)
	var chips:int=fifth.chips
	expect(M.refresh(fifth) and fifth.chips==chips-cost,"charged amount matches the price shown")
	fifth.market_credit=true
	expect(M.refresh_price(fifth)==0 and M.refresh(fifth) and not fifth.market_credit,"credit still grants a free refresh")

func _initialize()->void:
	baseline()
	growth()
	routes()
	refreshes()
	print("Ascent ",checks," checks, ",failures," failures")
	quit(int(failures>0))
