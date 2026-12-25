class_name Market
extends RefCounted
const B=preload("res://scripts/core/builds.gd")
const D=preload("res://scripts/core/data.gd")

static func capacity(s: Dictionary) -> int:
	return mini(8,s.slots+(2 if 48 in s.active else 0))

static func move(s: Dictionary,rid: int, sell: bool=false, swap: int=0) -> bool:
	if s.phase not in ["map","shop","reward"]: return false
	var a: Array=s.active.duplicate()
	var b: Array=s.reserve.duplicate()
	if not (rid in a or rid in b): return false
	var source: Array=a if rid in a else b
	var dest: Array=b if rid in a else a
	if swap:
		if swap not in a and swap not in b: return false
		var second: Array=a if swap in a else b
		var ix:=source.find(rid)
		second[second.find(swap)]=rid
		source[ix]=swap
	else:
		source.erase(rid)
		if not sell: dest.append(rid)
	var cap:=mini(8,s.slots+(2 if 48 in a else 0))
	while a.size()>cap: b.append(a.pop_back())
	if b.size()>3: return false
	s.active=a
	s.reserve=b
	if sell: s.chips+=int(s.paid.get(rid,0)/2.0)
	if s.phase=="map":DiceRun.refresh_adaptation(s)
	return true

static func give(s: Dictionary,rid: int,price: int=0) -> bool:
	if rid<1 or rid>B.LAST or rid in range(69,78):return false
	if rid in s.owned:
		if (rid not in s.active and rid not in s.reserve) or s.ranks.get(rid,1)>=3:return false
		s.ranks[rid]=s.ranks.get(rid,1)+1
		s.stats.upgrades+=1
		s.paid[rid]=s.paid.get(rid,0)+price
		return true
	if s.active.size()<capacity(s): s.active.append(rid)
	elif s.reserve.size()<3: s.reserve.append(rid)
	else: return false
	s.owned.append(rid)
	s.paid[rid]=price
	return true

static func pick(s: Dictionary,kind: String,exclude: Array,rare: bool,stream: String,minimum: int=0) -> int:
	var pools: Array=[[],[],[],[],[]]
	var weights: Array=D.balance.rare_weights if rare else D.balance.weights
	for id in range(1,B.LAST+1 if kind=="r" else 26):
		if id>=69 and id<=77:continue
		if id not in exclude: pools[int(D.items[kind+str(id)].tier)].append(id)
	var total:=0
	for i in range(minimum,5):
		if pools[i].size(): total+=int(weights[i])
	if not total: return 0
	var val:=D.rand(s,stream,total)
	for i in range(minimum,5):
		if not pools[i].size(): continue
		val-=int(weights[i])
		if val<0: return pools[i][D.rand(s,stream,pools[i].size())]
	return 0

static func cache_hand(s:Dictionary,index:int)->int:
	if s.route.get("type")!="cache" or s.free!="treasury":return -1
	return [5,4,7][index] if s.stage%5==1 else [0,3,6][index]

const START_PATHS=[63,64,65]

static func paths_open(s:Dictionary)->bool:
	if s.phase!="shop" or s.free or s.stage>=5 or s.stats.path_shop!=s.stage:return false
	for rid in START_PATHS:
		if rid in s.owned:return false
	return true

# The shop locks in the coin at entry. Neither moving the relic into reserve
# nor refreshing the shelves can reset the one free purchase.
static func coin_price(s:Dictionary,price:int)->int:
	if not s.get("counterfeit",false):return price
	return 0 if s.stats.buys==s.shop_start else price+3

static func price_shelf(s:Dictionary)->void:
	if not s.get("counterfeit",false):return
	for g in s.goods:
		if g.sold:continue
		if not g.has("ticket"):g.ticket=g.price
		g.price=coin_price(s,g.ticket)

static func path_price(s:Dictionary,rid:int)->int:
	var price:=coin_price(s,int(D.balance.path_price))
	for offer in s.goods:
		if offer.kind=="r" and offer.id==rid:price=mini(price,offer.price)
	return price

# The extra display has no random stock. Consume any matching single offer as well.
static func buy_path(s:Dictionary,rid:int)->bool:
	if rid not in START_PATHS or not paths_open(s):return false
	var price:=path_price(s,rid)
	if price>s.chips or not give(s,rid,price):return false
	s.chips-=price
	s.stats.buys+=1
	s.stats.path_relic=rid
	for g in s.goods:
		if g.kind=="r" and g.id==rid:
			g.sold=true
			g.claimed=true
	price_shelf(s)
	return true

static func shop_price(s:Dictionary,kind:String,base:int=0)->int:
	if not base:base=int(D.balance.upgrades[kind])
	var surcharge:=2*int(s.kit==7 and kind in ["face","m","kit","etch","body","multi","value","points"])
	return base+int(D.difficulty_index(s.diff)/2.0)+surcharge

# Each family offers one exact item. Inspecting the board never samples a run stream.
const FAMILIES=[[94,95,96,97],[98,99,100,101],[102,103,104,105],[106,107,108,109],[110,111,112,113]]

static func order_board(s:Dictionary)->Array:
	if s.phase!="shop" or s.free or s.order_taken:return []
	var exclude:Array=s.owned.duplicate()
	for g in s.goods:
		if g.kind=="r":exclude.append(g.id)
		elif g.kind=="bag":exclude.append_array(g.choices)
	var result:=[]
	for i in FAMILIES.size():
		var family:Array=FAMILIES[i]
		var first:=posmod(hash([s.key,s.stage,i])+s.refresh,family.size())
		var pick:=0
		var partner:=false
		for j in family.size():
			var rid:int=family[(first+j)%family.size()]
			if rid in exclude:continue
			if not pick:pick=rid
			if (rid^1) in s.active:
				pick=rid
				partner=true
				break
		if not pick:continue
		var base:int=D.balance.prices[int(D.items["r"+str(pick)].tier)][0]
		var cost:=maxi(3,base-int(D.balance.partner_discount)) if partner else base+int(D.balance.order_fee)
		result.append({"id":pick,"price":coin_price(s,shop_price(s,"r",cost)),"partner":partner,"family":i})
	return result

static func order(s:Dictionary,slot:int,rid:int)->bool:
	var offers:=order_board(s)
	if slot<0 or slot>=offers.size() or offers[slot].id!=rid:return false
	var price:int=offers[slot].price
	if s.chips<price or not give(s,rid,price):return false
	s.order_taken=true
	s.chips-=price
	s.stats.buys+=1
	s.stats.orders+=1
	price_shelf(s)
	return true

static func skipping(s:Dictionary)->bool:
	return s.phase=="shop" and not s.free and s.stats.buys==s.shop_start and not s.refresh

static func close_shop(s:Dictionary)->void:
	if not skipping(s):return
	s.stats.skipped+=1
	var ids:=D.relics(s)
	if 96 in ids:s.greed=mini(int(D.balance.greed_cap),s.greed+1)
	if 97 in ids:
		s.chips+=3
		s.stats.earned+=3

static func generate(s: Dictionary,free: String="") -> void:
	s.goods=[]
	if free:s.counterfeit=false
	if not free and not s.refresh:
		s.counterfeit=117 in D.relics(s)
		s.shop_start=s.stats.buys
		s.order_taken=false
	if not free and s.stage<5 and not s.stats.path_shop:s.stats.path_shop=s.stage
	var stream: String="reward" if free else "shop"
	var rare: bool=s.route.kind>0
	var exclude: Array=s.owned.duplicate()
	var kinds:=["r","m","level","face","points","value","multi","body","slot","use","etch","bag","kit","r","use","m"]
	var list: Array=["r","m" if D.rand(s,stream,3) else "etch","level",kinds[D.rand(s,stream,kinds.size())],kinds[D.rand(s,stream,kinds.size())]]
	if free=="lab":list=["etch","etch","etch"]
	if free=="black":list=["r","r","m","m","etch"]
	if free=="vault":list=["r","m","etch"]
	if free=="gift":list=["bag"]
	if free=="epic":list=["m","m","m"]
	if free=="training": list=["level"]
	if free=="workshop": list=["face","m","multi","body","points"]
	if free=="treasury": list=["r","r","r"]
	# A level investment or a streak opens a matching lead on the first shelf.
	var lead:=0
	if not free and s.refresh==0 and s.stage>=3:
		var leads:=[]
		if maxi(s.levels[2],s.levels[3])>=3:leads.append_array([103,102,108])
		if 64 in s.active:leads.push_front(79)
		if s.stats.hot>=2:leads.append_array([94,95])
		if s.levels[5]>=3:leads.append_array([104,105])
		for rid in leads:
			if rid not in exclude and shop_price(s,'r',int(D.balance.prices[int(D.items['r'+str(rid)].tier)][0]))<=s.chips:
				lead=rid
				break
	var showcase:Array=[]
	if s.get("route",{}).get("type")=="cache":
		for rid in ([63,64,65] if s.stage%5==1 else [66,67,68]):
			if rid not in exclude:showcase.append(rid)
	if free=="rare": list=["r"]
	for kind in list:
		var id:=0
		var price:=0
		var choices: Array=[]
		if kind=="slot" and s.slots>=8: kind="value"
		if kind=="bag" or kind=="kit":
			for j in 3:
				var k: String="r" if kind=="bag" else "m"
				var item:=pick(s,k,exclude if k=="r" else choices,rare,stream)
				if item:
					choices.append(item)
					if k=="r": exclude.append(item)
			if choices.size()<3: kind="points"
		if kind in ["r","m"]:
			id=pick(s,kind,exclude if kind=="r" else [],rare or free=="treasury",stream,2 if free in ["rare","vault","black"] else (3 if free=="epic" else 0))
			if kind=="r" and lead and not s.goods:id=lead
			if kind=="r" and showcase and free=="treasury":id=showcase.pop_front()
			if not id: kind="multi"
			else:
				if kind=="r": exclude.append(id)
				var prices: Array=D.balance.prices[int(D.items[kind+str(id)].tier)]
				price=int(prices[0])+D.rand(s,stream,int(prices[1]-prices[0]+1))
		if kind=="etch":
			id=1+D.rand(s,stream,11)
			if free in ["lab","vault","black"]:id=[5,6,9,10,11][D.rand(s,stream,5)]
			while s.goods.any(func(g):return g.kind=="etch" and g.id==id):
				id=id%11+1
		if kind=="use": id=1+D.rand(s,stream,8)
		s.goods.append({"kind":kind,"id":id,"price":0 if free and free!="black" else shop_price(s,kind,price),"choices":choices,"sold":false})
	if not free:
		if lead:
			s.goods[0].price=shop_price(s,"r",int(D.balance.prices[int(D.items["r"+str(lead)].tier)][0]))
			s.goods[0].lead=true
		# Offer a missing partner and a duplicate on independent shelves.
		var partners:=[]
		for group in B.K.SETS.slice(3):
			if group[0] in s.active and group[1] not in exclude:partners.append(group[1])
			if group[1] in s.active and group[0] not in exclude:partners.append(group[0])
		if partners and (s.stage+s.refresh)%2==0:
			var partner:int=partners[D.rand(s,stream,partners.size())]
			var low:int=D.balance.prices[int(D.items["r"+str(partner)].tier)][0]
			s.goods[3]={"kind":"r","id":partner,"price":shop_price(s,"r",maxi(3,low-int(D.balance.partner_discount))),"choices":[],"sold":false,"partner":true}
		var copies:=[]
		for rid in s.active+s.reserve:
			if s.ranks.get(rid,1)<3:copies.append(rid)
		if copies and s.stage>=4 and (s.stage+s.refresh)%2==1:
			var rid:int=copies[D.rand(s,stream,copies.size())]
			var next:int=s.ranks.get(rid,1)+1
			s.goods[4]={"kind":"r","id":rid,"price":shop_price(s,"r",int(D.balance.rank_cost)+int(D.balance.rank_step)*(next-2)),"choices":[],"sold":false,"rank":next}
	s.free=free
	s.phase="shop"
	price_shelf(s)

static func refresh_price(s: Dictionary) -> int:
	if s.market_credit or (17 in s.active and s.refresh==0):return 0
	var price:=mini(int(D.balance.refresh_cap),int(D.balance.refresh)+s.refresh)
	if D.ascent(s.diff)>=5 and s.refresh>0:price+=2
	return price

static func refresh(s: Dictionary,token: bool=false) -> bool:
	if s.phase!="shop" or s.free: return false
	var price:=0 if token else refresh_price(s)
	if s.chips<price: return false
	s.chips-=price
	if not token:s.market_credit=false
	s.refresh+=1
	generate(s)
	return true

static func upgrade(s: Dictionary,kind: String,id: int,di: int,f: int,v: int,hand: int,price: int) -> bool:
	if di<0 or di>=5 or f<0 or f>=6 or v<1 or v>6 or hand<0 or hand>=9: return false
	var d: Dictionary=s.dice[di]
	match kind:
		"r","bag": return give(s,id,price)
		"m","kit":
			if d.trait_id==id or id<1 or id>25: return false
			d.trait_id=id
			d.growth=0
			s.stats.mods.append(id)
		"etch":
			if id not in range(1,12) or d.etch[f]==id:return false
			d.etch[f]=id
			s.stats.etch.append(id)
		"level": s.levels[hand]+=1
		"face":
			if d.faces[f]==v: return false
			d.faces[f]=v
		"points": d.bonus[f]+=30
		"body": d.points+=15
		"value": s.cost[v]+=15
		"multi": s.plus[v]+=2
		"slot":
			if s.slots>=8: return false
			s.slots+=1
		"use":
			if s.uses.size()>=2: return false
			s.uses.append([id,price])
		_: return false
	return true

static func buy(s: Dictionary,index: int,di: int=0,f: int=0,v: int=1,hand: int=2,choice: int=0,credit:bool=false) -> bool:
	if s.phase!="shop" or index<0 or index>=s.goods.size(): return false
	var g: Dictionary=s.goods[index]
	if credit and (s.mode==3 or 60 not in s.active or s.debt or s.free or not g.price):return false
	if s.free=="black" and s.debt:return false
	if g.sold or (not credit and s.chips<g.price): return false
	var id: int=g.id
	if g.kind in ["bag","kit"]:
		if choice<0 or choice>=g.choices.size(): return false
		id=g.choices[choice]
	if g.kind in ["r","bag"] and id in s.owned and not g.has("rank"):return false
	if g.has("rank") and (id not in s.owned or s.ranks.get(id,1)+1!=g.rank):return false
	if not upgrade(s,g.kind,id,di,f,v,hand,g.price): return false
	var hand_bonus:=cache_hand(s,index)
	if hand_bonus>=0:s.levels[hand_bonus]+=1
	g.sold=true
	g.claimed=true
	if s.free=="black":s.debt=1
	if credit:s.debt=1
	else:s.chips-=g.price
	if g.price or not s.free:s.stats.buys+=1
	price_shelf(s)
	if s.free:
		for item in s.goods: item.sold=true
	return true
