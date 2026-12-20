extends SceneTree

const Run=preload("res://scripts/core/run.gd")
const Elites=preload("res://scripts/core/elites21.gd")
const Save=preload("res://scripts/core/storage.gd")
const PAIR=[1,1,2,3,5]
var checks:=0
var bad:=0

func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:
		print("FAIL ",msg)
		bad+=1

func fight(affix:String,art:String="lynx14",challenge:int=0)->Run:
	var game:=Run.new("MOD21")
	var s:=game.s
	s.stage=7
	var node:Dictionary=s.map[6][0]
	node.art=art
	node.challenge=challenge
	node.affix21=affix
	check(game.start(0),"elite entry")
	s.tries=6
	return game

func generation()->void:
	var seen:={}
	for mode in [0,3]:
		var s:=Run.new("MAP21",0,{},0,mode).s
		var copy:Dictionary=s.streams.duplicate()
		check(s.map==Run.new("MAP21",0,{},0,mode).s.map,"repeatable")
		for i in s.map.size():
			var variants:=[]
			for node in s.map[i]:
				if not node.elite or i<5:
					check(not node.has("affix21"),"ordinary")
					continue
				var affix:String=node.affix21
				seen[affix]=true
				check(affix in Elites.AFFIXES,"known modifier")
				if mode==3:check(affix=="armor21","one attempt")
				else:check(affix not in variants,"fork")
				variants.append(affix)
				var rebuilt:Dictionary=node.duplicate()
				rebuilt.erase("affix21")
				Elites.decorate(s,rebuilt,i+1)
				check(rebuilt==node,"stable on regeneration")
		check(copy==s.streams,"no extra draws")
	check(seen.size()==Elites.AFFIXES.size(),"all modifiers generated")

func turn(game:Run)->Dictionary:
	check(game.roll(false,PAIR),"roll")
	var before:=game.s.duplicate(true)
	var hit:=game.forecast()
	check(game.forecast()==hit and game.s==before,"preview isolation")
	check(game.bank() and game.last.attack==hit,"same commit")
	check(game.s.bank==hit.bank and game.s.fight.hp==hit.hp,"bank and HP")
	return hit

func guard_and_greed()->void:
	var game:=fight("armor21","moth14")
	check(game.s.fight.block==floor(game.s.target*.12),"opening shield")
	check(not turn(game).damage,"opening block")
	check(turn(game).damage>0,"shield not renewed")
	game=fight("greed21")
	var s:=game.s
	var plain:Dictionary=s.route.duplicate()
	plain.erase("affix21")
	var pay:=Run.R.payout(s,s.route)
	check(pay==Run.R.payout(s,plain)+5,"bonus")
	check(turn(game).tax==2 and s.fight.tax==2,"greedy reply")
	s.defer=s.target*2.
	check(not turn(game).tax and s.fight.tax==2,"no tax after death")
	check(s.paid_out==pay-2+s.tries+int(Run.D.balance.clean_bonus),"net payout")
	game=fight("greed21","moth14")
	check(turn(game).tax==4,"stacks with native theft")
	game.s.fight.stun=true
	check(turn(game).tax==0 and game.s.fight.tax==4,"jam blocks added theft")

func rage_and_curse()->void:
	var game:=fight("rage21","moth14")
	game.s.fight.block=game.s.target
	var blocked:=turn(game)
	check(not blocked.damage and not blocked.block and game.s.fight.rage21==0,"blocked hit")
	for tier in [1,2,3,3]:
		game.s.defer=floor(game.s.target*.11)
		var hit:=turn(game)
		check(game.s.fight.rage21==tier and hit.block==floor(game.s.target*.03*tier+.000001),"rage cap")
	game=fight("rage21")
	var layered:=turn(game)
	check(layered.block==floor(game.s.target*.12)+floor(game.s.target*.03+.000001),"native shield plus rage")
	game=fight("curse21","lynx14",2)
	var curse:=turn(game)
	check(curse.effect=="hex17" and curse.marked in range(4),"valid mark")
	check(game.s.fight.marked==curse.marked,"committed curse")
	check(game.roll(false,[0,0,0,0]),"score ones")
	var second:=game.forecast()
	check(second.cursed and not second.effect,"trigger previous and avoid next")
	game=fight("curse21","warden14")
	check(turn(game).effect=="ice17","native mark takes priority")

func revival()->void:
	var game:=fight("immortal21")
	game.s.defer=game.s.target*2.
	var first:=turn(game)
	check(first.get("revived21",-1)==0 and game.s.phase=="round","lethal rebirth")
	check(first.hp[0]==floor(game.s.target*.25) and first.hp[0]+game.s.bank==game.s.target,"health restored")
	check(Save.save("elite.dat",game.s),"save elite")
	var saved:=Save.read("elite.dat")
	check(saved==game.s,"state survives reload")
	if not saved:return
	game=Run.new("",0,saved)
	game.s.defer=game.s.target*2.
	var second:=turn(game)
	check(second.get("revived21",-1)<0 and game.s.phase=="reward","cannot revive twice")
	for method in ["last","stun"]:
		game=fight("immortal21")
		if method=="last":game.s.tries=1
		else:game.s.fight.stun=true
		game.s.defer=game.s.target*2.
		check(turn(game).hp[0]==0 and game.s.phase=="reward","no response "+method)
	game=fight("immortal21")
	game.s.target=Run.P.from_log(39.)
	Run.Combat.enter(game.s)
	game.s.defer=Run.P.mul(game.s.target,2.)
	var large:=turn(game)
	check(large.get("revived21",-1)==0 and Run.P.fmt(large.hp[0])=="2.500e+38","endless rebirth")
	check(absf(Run.P.exponent(Run.P.add(large.hp[0],large.bank))-39.)<.000001,"endless HP plus bank")

func _initialize()->void:
	Save.prefix="user://qa21_affixes_"
	generation()
	guard_and_greed()
	rage_and_curse()
	revival()
	print("Elites21 ",checks," checks, ",bad," failures")
	quit(int(bad>0))
