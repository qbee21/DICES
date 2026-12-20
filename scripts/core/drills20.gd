extends RefCounted

const Run=preload("res://scripts/core/run.gd")
const ROSTER=["boss1","pack","boss2","medics","boss3","sappers","boss4","winter17","oracle17"]
const STAGES=[5,2,10,7,15,12,20,5,10]
const SQUADS=["pack","medics","sappers"]

# A lesson always owns its streams and uses the regular combat and scoring rules.
static func deal(index:int)->Run:
	var art:String=ROSTER[index]
	var game:=Run.new("DRILL20-"+art)
	var s:=game.s
	s.stage=STAGES[index]
	var kind:="pack" if art in SQUADS else "boss"
	for node in s.map[s.stage-1]:
		if node.type==kind:
			var room:Dictionary=node.duplicate()
			room.art=art
			room.hidden=art in Run.Boss.HIDDEN.values()
			game.begin_fight19(room)
			break
	var f:Dictionary=s.fight
	var faces:=[1,1,2,3,5]
	# Stored points put the bosses just within reach of their second phase.
	s.defer=floor(s.target*.47)
	match art:
		"pack","sappers":
			s.defer=floor(s.target*.32)
			f.pick=1
			if art=="sappers":f.turn=1
		"medics":
			s.defer=floor(s.target*.41)
		"boss2":
			faces=[5,1,1,2,3]
		"boss3":
			faces=[5,5,1,2,3]
		"boss4":
			f.turn=1
			f.cast=[4,4,5]
			f.aim=4
		"winter17":
			f.turn=2
			f.second=true
			f.cast=[5,6,2]
			f.aim=5
			faces=[4,1,1,2,3]
		"oracle17":
			faces=[5,5,1,1,2]
	if not game.roll(false,faces):push_error("Invalid training hand "+art)
	return game

# The live checklist and the final verdict use the same predicates.
static func objectives(art:String,hit:Dictionary)->Dictionary:
	match art:
		"boss1":return {"noShield20":hit.block==0,"noIce20":not hit.effect}
		"pack":return {"thiefOut20":hit.hp[0]==0,"safeCoins20":not hit.tax}
		"boss2":return {"six20":hit.timed,"charge10_20":hit.plan.charge==1,"noShield20":not hit.block}
		"medics":return {"guardOut20":hit.hp[1]==0,"noHeal20":not hit.heal}
		"boss3":return {"bounty20":hit.bounty>0,"safeCoins20":not hit.tax}
		"sappers":return {"fuseOut20":hit.hp[0]==0,"alive20":hit.hp[1]>0}
		"boss4":return {"noEcho20":not hit.echo,"noShield20":not hit.block}
		"winter17":return {"noIce20":not hit.effect,"charge20_20":hit.plan.charge==2}
		"oracle17":return {"h6":hit.hand==6,"noShield20":not hit.block}
	return {}

static func solved(art:String,hit:Dictionary)->bool:
	var goals:=objectives(art,hit)
	return not goals.is_empty() and not goals.values().has(false)
