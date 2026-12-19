extends RefCounted
const P=preload("res://scripts/core/numbers.gd")
const D=preload("res://scripts/core/data.gd")
const M=preload("res://scripts/core/market.gd")

static func init(s:Dictionary)->void:
	s.side={"rolls":0,"rerolls":0,"hot":0,"one":false,"hot_one":false,"held":false,"houses":0,"attempts":0,"done":false,"paid":false,"prize":"","secured":false}
	s.stake=false

static func progress(s:Dictionary)->Array:
	var g:Dictionary=s.side
	match s.contract:
		0:return [g.attempts,1]
		1:return [int(not g.one),1]
		2:return [g.rerolls,5]
		3:return [g.houses,2]
		4:return [int(not g.held),1]
		5:return [mini(3,int(s.bank/maxf(1,s.target))),3]
		6:return [g.hot,2]
	return [0,0]

static func update(s:Dictionary)->void:
	if s.contract<0:return
	var p:=progress(s)
	s.side.done=p[0]>=p[1] and (s.contract!=0 or s.side.attempts==1)
	if s.contract==5:s.side.done=s.bank>=P.mul(s.target,3)

static func finished(s:Dictionary)->void:
	if s.contract<0 or s.side.paid:return
	update(s)
	s.side.paid=true
	if not s.side.done:return
	s.stats.contracts+=1
	match s.contract:
		0:
			s.chips+=5
			s.stats.earned+=5
			s.paid_out+=5
		1:s.side.prize="workshop"
		2:s.side.prize="rare"
		3:s.levels[6]+=2
		4:s.side.prize="gift"
		5:s.market_credit=true
		6:s.side.prize="epic"

static func can_push(s:Dictionary)->bool:
	return s.route.type=="fight" and s.contract in [2,3,5,6] and not s.side.done and s.tries>0 and not s.side.secured

static func choose(s:Dictionary,accept:bool)->bool:
	if s.phase!="map":return false
	s.contract=s.missions[s.stage-1] if accept else -1
	return true
