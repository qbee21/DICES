extends RefCounted
const Run=preload("res://scripts/core/run.gd")
const M=preload("res://scripts/core/market.gd")
const P=preload("res://scripts/core/numbers.gd")
const names=["careful","aggressive","random","pair","five","reroll","economy","adaptive"]
var random:=RandomNumberGenerator.new()
var mode:=0
var metrics:Dictionary={}

func measure(group:String,id:int)->void:
	var counts:Dictionary=metrics[group]
	counts[id]=counts.get(id,0)+1

var powers19:=false
var abilities19:=false
var shop19:=false
var material_policy:=0
var order_trial:=false
var secret_trial:=false
var on_map:Callable
var chapter_trial:=false
var desired_path:=0
var trial_uses:=0
var trial_turns:=0
var trial_offer:=false

func play(number:int,style:int) -> Dictionary:
	mode=style
	trial_uses=0
	trial_turns=0
	trial_offer=false
	random.seed=number
	var resonated:=false
	var r:=Run.new("SIM"+str(number))
	var s:=r.s
	for step in 3000:
		match s.phase:
			"map":
				if on_map.is_valid():on_map.call(s)
				if chapter_trial and s.stage>5:return s
				var open:=[]
				var index:=-1
				var best:=-1000
				for i in s.map[s.stage-1].size():
					if not Run.R.accessible(s,i):continue
					open.append(i)
					var node:Dictionary=s.map[s.stage-1][i]
					var score:int={"fight":5,"pack":3,"cache":2,"elite":0,"boss":10}[node.type]
					if node.type=="cache" and (s.stage==1 or (mode in [0,4,7] and s.active.size()<5)):score=8
					if mode==1 and node.elite and node.challenge not in [2,7,10] and s.stage>2:score=7
					if mode==6 and node.room=="shop":score+=2
					if mode==7 and node.type=="pack" and node.room in ["workshop","training"]:score+=4
					if score>best:
						best=score
						index=i
				if mode==2:index=open[random.randi_range(0,open.size()-1)]
				if chapter_trial and s.stage==1:index=0
				if s.map[s.stage-1][index].type!="cache" and s.missions[s.stage-1] in [0,1,2,4,5]:Run.C.choose(s,true)
				var alt:bool=s.map[s.stage-1][index].type=="boss" and mode in [1,2] and (number+s.stage)%2==0
				var challenge:=""
				if secret_trial and s.seals.has(s.stage):
					challenge=s.seals[s.stage].back()
					alt=false
				if not r.start(index,alt,challenge):return {}
				if powers19 and (number+s.stage)%2==0 and s.phase=="round":Run.Rooms.detour19(s)
			"round":
				var before:int=s.banks
				turn(r)
				if metrics and s.banks>before:
					metrics.banks+=1
					if metrics.has("resonance") and r.last.preview.has("resonance"):
						var combo:Dictionary=r.last.preview.resonance
						var tally:Dictionary=metrics.resonance
						tally.banks+=1
						tally.tiers[combo.count]=tally.tiers.get(combo.count,0)+1
						tally.families[combo.family]=tally.families.get(combo.family,0)+1
						if not resonated:
							resonated=true
							tally.runs+=1
							tally.first[s.stage]=tally.first.get(s.stage,0)+1
					for event in r.last.preview.log:
						if event[0].begins_with("r"):measure("activated",int(event[0].substr(1)))
						if event[0].begins_with("y"):measure("sets",int(event[0].substr(1)))
				if chapter_trial and s.banks>before:
					if s.stage==5:trial_turns+=1
					if desired_path and s.stats.path_relic==desired_path:
						for e in r.last.preview.log:
							if e[0]=="r"+str(desired_path):trial_uses+=1
			"reward":
				if Run.T.choices(s):
					var picks:Array=[[0,1,2],[2,2,2],[0,0,0],[2,2,0],[2,0,2],[1,1,1],[0,0,0],[2,2,1]][mode]
					if not r.take_trophy(picks[int(s.stage/5.)-1]):return {}
				if mode==2 and Run.E.stake(s):r.gamble(number%2)
				r.advance()
			"push":r.push(false)
			"room":
				if Run.E.special(s.free):
					var pick:int=1 if mode in [0,6] else 0
					if not Run.E.act(s,pick):Run.E.act(s,1-pick)
				if powers19:
					if s.free=="arena19" and Run.Rooms.wave19(r):continue
					if s.free in ["forge","grandforge"]:
						var slot:=0
						for j in 5:
							if not s.dice[j].trait_id:
								slot=j
								break
						Run.Forge19.apply(s,1,slot,0,0)
					else:Run.Rooms.auto19(s)
				if shop19 and s.chips>=8 and Run.Rooms.visit19(s):continue
				if s.free in ["arcade","casino","forge"] and not s.event.done:Run.Rooms.act(s,0,0,0,1)
				r.advance()
			"shop":
				if chapter_trial and M.paths_open(s):
					trial_offer=true
					if desired_path:M.buy_path(s,desired_path)
				if metrics:
					if not s.free:metrics.visits+=1
					for stock in s.goods:
						if stock.kind=="r":
							measure("offered",stock.id)
							if stock.get("partner",false):metrics.partners+=1
						if stock.kind=="bag":
							for rid in stock.choices:measure("offered",rid)
				var buys:int=s.stats.buys
				if not order_trial or not apply_orders(s):shop(r)
				if metrics and not s.free and buys==s.stats.buys:metrics.skips+=1
				r.advance()
			"lost","victory": return s
	push_error("strategy loop")
	return {}

func turn(r:Run) -> void:
	var s:=r.s
	if not r.choosing():
		r.roll()
		return
	var f:Dictionary=s.fight
	if s.route.type=="pack" and not f.turn and r.total()>=f.hp[0]:r.tactic("target",1)
	if s.route.type=="boss" and s.tries>1 and mode!=2 and P.add(r.forecast().damage,s.bank)<s.target:
		if f.turn%2==0 and not f.mask:
			r.tactic("pin",1)
			r.tactic("pin",2)
		elif f.turn%2 and f.flip<0:r.tactic("flip",0)
	if 64 in s.active and s.side.rerolls>=2 and not f.stun and not f.spent:r.tactic("jam",0)
	if mode in [6,7] and r.can_exchange() and r.forecast().bank<s.target:
		var best:float=r.forecast().bank
		var candidate:=-1
		for i in s.values.size():
			var option:=r.exchange_preview(i)
			if option and option.hit.bank>best:
				best=option.hit.bank
				candidate=i
		if candidate>=0 and (best>=s.target or s.tries==1):r.exchange(candidate)
	if (powers19 or abilities19) and s.charge19 and (s.tries==1 or s.route.type=="boss") and r.forecast().bank<s.target:
		var best:float=r.forecast().bank
		var candidate:=Vector2i(-1,-1)
		for family in Run.Actions19.available(s):
			for i in s.values.size():
				var opt:=r.power_preview(family,i)
				if opt and opt.hit.bank>best:
					best=opt.hit.bank
					candidate=Vector2i(family,i)
		if candidate.x>0:r.power(candidate.x,candidate.y)
	var strike:=r.forecast()
	var current:float=strike.net
	var won:bool=strike.bank>=s.target
	var threshold:float=[0.35,1.4,0.5,0.7,1.1,1.2,0.82,0.85][mode]
	var stop:bool=current*maxi(1,s.tries)>=s.target*threshold
	if mode==2: stop=random.randf()<0.45
	if won or Run.Heat.full(s) or (stop and s.tries>1 and (mode!=5 or s.series>=3)):
		r.bank()
		return
	if r.preview.hot:
		r.roll(true)
		return
	var v:int=1
	for value in [1,5,6,2,3,4]:
		if s.values.count(value)>s.values.count(v): v=value
	var hold:int=s.locked
	if mode in [3,5] and r.preview.id==2: hold|=r.preview.mask
	elif mode==2: hold|=1<<random.randi_range(0,s.values.size()-1)
	elif mode in [4,7] and 1 in s.values: v=1
	if not s.locked or mode not in [3,5]:
		for i in s.values.size():
			if s.values[i]==v and (hold|(1<<i))!=r.full_mask(): hold|=1<<i
	for i in s.values.size():
		if hold&(1<<i) and not s.held&(1<<i): r.toggle(i)
	if mode==5 and r.next_risk()>=2 and s.tries>1:
		for i in s.values.size():
			if not hold&(1<<i) and (hold|(1<<i))!=r.full_mask() and (s.values[i] in [1,5] or r.preview.mask&(1<<i)):
				r.toggle(i)
				break
	if r.next_risk()>=2 and mode!=1 and s.tries>1:
		r.bank()
		return
	if not r.roll(): r.bank()

# Optional study. Prefer a new slot, then minimize or maximize the number
# of matching pairs of primary materials using only the visible kit choices.
func choose_material(dice:Array,stock:Dictionary)->Vector2i:
	var counts:=[0,0,0,0,0,0]
	for die in dice:counts[Run.S.family(die.trait_id)]+=1
	var options:Array=stock.choices if stock.kind=="kit" else [stock.id]
	var best:=-99
	var result:=Vector2i.ZERO
	for slot in dice.size():
		var old:int=dice[slot].trait_id
		var group:=Run.S.family(old)
		if counts[0] and group:continue
		for option in options.size():
			var trait_id:int=options[option]
			if trait_id==old:continue
			var new_group:=Run.S.family(trait_id)
			var gained:int=counts[new_group]-int(new_group==group)
			var lost:int=counts[group]-1 if group else 0
			var score:=material_policy*(gained-lost)
			if score>best:
				best=score
				result=Vector2i(slot,option)
	return result

func shop(r:Run) -> void:
	var s:=r.s
	var order: Array=range(s.goods.size())
	var weights:={"r":7,"m":6,"level":5,"etch":7,"body":3,"multi":8,"value":6,"face":9,"points":4,"bag":8,"kit":7,"slot":1}
	if mode==3: weights.level=12
	if mode==6: weights.r=10
	if mode==5: weights.m=10
	if s.free=="treasury" and s.route.type=="cache":
		var preferred:int=[66,65,66,67,65,64,67,63][mode]
		for i in order.duplicate():
			if s.goods[i].id==preferred:order.erase(i);order.push_front(i)
	if mode==2:
		for i in order.size():
			var j:=random.randi_range(i,order.size()-1)
			var tmp=order[j]
			order[j]=order[i]
			order[i]=tmp
	else: order.sort_custom(func(i,j):return weights.get(s.goods[i].kind,0)>weights.get(s.goods[j].kind,0))
	for i in order:
		var g:Dictionary=s.goods[i]
		var di:=0
		for j in 5:
			if g.kind=="face" and s.dice[j].faces.count(1)<s.dice[di].faces.count(1): di=j
			if g.kind in ["m","kit"] and not s.dice[j].trait_id: di=j
		var face:int=s.dice[di].faces.find(2)
		if face<0:face=s.dice[di].faces.find(3)
		if face<0:face=s.dice[di].faces.find(4)
		var hand:int=2 if mode in [0,3,5] else (8 if mode==4 else s.stats.hands.find(s.stats.hands.max()))
		var choice:=0
		if material_policy and g.kind in ["m","kit"]:
			var pick:=choose_material(s.dice,g)
			di=pick.x
			choice=pick.y
		M.buy(s,i,di,maxi(0,face) if g.kind=="face" else 0,1,hand,choice)
		if Run.G.evo(s,hand):r.evolve(hand,1 if mode!=6 else 2)
	for i in range(s.uses.size()-1,-1,-1):
		if s.uses[i][0] in [3,4,5,6]:r.use_item(i,0,1,1,2)

# Optional decision probe. Default strategies are unchanged for paired comparisons.
func apply_orders(s:Dictionary)->bool:
	if s.free:return false
	if mode==6 and 96 in s.active and s.greed<3 and s.stage<=12:return true
	if s.active.size()>=M.capacity(s):return false
	var preferred:Array={3:[103,102,108],5:[95,94,108,109],6:[96,97,113]}.get(mode,[])
	var offers:=M.order_board(s)
	for rid in preferred:
		for i in offers.size():
			if offers[i].id==rid and s.chips>=offers[i].price:
				M.order(s,i,rid)
				return false
	return false
