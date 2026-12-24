extends RefCounted

const Run=preload("res://scripts/core/run.gd")
const ROSTER=["boss1","pack","boss2","medics","boss3","sappers","boss4","winter17","oracle17"]
const STAGES=[5,2,10,7,15,12,20,5,10]
const SQUADS=["pack","medics","sappers"]
# Face indices, required hand, and points still needed for a one-hit win.
const FINISHERS={
	"boss1":[[1,1,0,3,5],4,100],
	"boss2":[[0,1,2,3,3],5,400],
	"boss3":[[5,5,1,0,3],3,100],
	"boss4":[[2,1,2,2,5],7,700],
	"winter17":[[3,4,4,4,4],8,1060],
	"oracle17":[[5,5,1,1,0],6,500],
}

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
	match art:
		"pack","sappers":
			s.defer=floor(s.target*.32)
			f.pick=1
			if art=="sappers":f.turn=1
		"medics":
			s.defer=floor(s.target*.41)
		_:
			s.dice[0].trait_id=1
			faces=FINISHERS[art][0]
			s.defer=s.target-FINISHERS[art][2]
	if not game.roll(false,faces):push_error("Invalid training hand "+art)
	return game

# The live checklist and the final verdict use the same predicates.
static func objectives(art:String,hit:Dictionary)->Dictionary:
	match art:
		"pack":return {"thiefOut20":hit.hp[0]==0,"safeCoins20":not hit.tax}
		"medics":return {"guardOut20":hit.hp[1]==0,"noHeal20":not hit.heal}
		"sappers":return {"fuseOut20":hit.hp[0]==0,"alive20":hit.hp[1]>0}
	if art in FINISHERS:
		var hand:int=FINISHERS[art][1]
		return {"h"+str(hand):hit.hand==hand,"noIce20":not hit.effect and hit.hp[0]==0}
	return {}

static func solved(art:String,hit:Dictionary)->bool:
	var goals:=objectives(art,hit)
	return not goals.is_empty() and not goals.values().has(false)
