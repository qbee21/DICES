extends SceneTree
const Run=preload("res://scripts/core/run.gd")
const Places=Run.Rooms
var checks:=0
var bad:=0

func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:
		bad+=1
		print("FAIL ",msg)

func trial(place:String,key:String="TRIAL19")->Run:
	var r:=Run.new(key)
	var s:=r.s
	for row in s.map:
		for node in row:
			if node.get("detour19")!=place:continue
			check(r.start(node.lane),"start "+place)
			var before:Array=s.map.duplicate(true)
			check(Places.detour19(s) and not Places.detour19(s) and s.map==before,"detour "+place)
			s.bank=s.target
			r.finish_attempt()
			while s.phase in ["reward","shop","room"] and s.free!=place:
				if not r.advance():break
			check(s.free==place and s.phase=="room","visit "+place)
			return r
		s.stage+=1
	check(false,"missing "+place)
	return r

func verify_rooms()->void:
	for mode in 4:
		for i in 12:
			var r:=Run.new("ROUTE"+str(i),0,{},0,mode)
			var found:={}
			for depth in r.s.goal:
				for node in r.s.map[depth]:
					if node.has("detour19"):
						found[node.detour19]=true
						check(node.type not in ["boss","cache"],"protected nodes")
						if node.detour19=="seer19":
							check(node.exits.any(func(n):return r.s.map[depth+1][n].type in ["fight","pack"]),"next destination exists")
			check(found.size()==6,"six branches")
	var alch:=trial("alchemist19")
	var s:=alch.s
	s.dice[2].growth=10
	s.dice[2].etch[3]=11
	var before:=s.duplicate(true)
	check(not Places.act(s,0,0,2,4) and s==before,"invalid mutation")
	check(Places.act(s,0,0,2,1) and s.dice[2].trait_id==s.event.options[1],"transmute")
	check(s.dice[2].etch[3]==11 and not s.dice[2].growth and s.chips==before.chips-2,"cost and preservation")
	check(not Places.act(s,0,0,1,1),"one action")
	var forge:=trial("grandforge")
	check(forge.s.event.bonus in Places.FUSIBLE,"forge compatible")
	for p in 2:
		var seer:=trial("seer19")
		s=seer.s
		var dest:Dictionary=s.map[s.stage][s.event.lane]
		var exits:Array=dest.exits.duplicate()
		check(Places.act(s,0,0,0,p) and dest.room==["grandforge","treasury"][p] and exits==dest.exits,"seer")
		check(seer.advance() and seer.start(dest.lane),"take path")
		var casino:=trial("casino19")
		s=casino.s
		Run.M.give(s,1)
		var streams:Dictionary=s.streams.duplicate()
		var cash:int=s.chips
		var index:=int(Run.D.rand(s.duplicate(true),"gamble",6)>=3)
		check(Places.act(s,1,0,0,index^p) and s.streams.dice==streams.dice,"gamble")
		check((1 in s.active)==(p==0) and s.chips==cash+(Places.stake19(s,1) if not p else 0),"stake resolved")
		check(not Places.act(s,1,0,0,index),"no second gamble")
		var curse:=trial("cursed19")
		s=curse.s
		s.mode=3 if p else 0
		check(Places.act(s,0,0,0,0) and s.event.offer in s.owned,"legend")
		check(s.bolts==2 if p else s.debt==1,"curse")
		var arena:=trial("arena19")
		s=arena.s
		s.charge19=0
		var lane:int=s.route.lane
		var trail:Array=s.trail.duplicate()
		var stage:int=s.stage
		for i in (3 if p else 1):
			cash=s.chips
			check(Places.wave19(arena) and s.phase=="round" and not Places.wave19(arena),"wave "+str(i))
			check(s.target==Places.wave_target19(s) and s.fight.hp.size()==2 and s.charge19==0,"wave setup")
			check(s.chips==cash-Places.FEES19[i],"wave cost")
			arena=Run.new("",0,s.duplicate(true))
			s=arena.s
			if p:
				arena.roll(false,[0,0,0,0,0])
				check(arena.bank(),"bank")
			else:
				s.tries=0
				arena.finish_attempt()
			check(s.phase=="room" and s.event.wave==i+1 and s.trail==trail and s.stage==stage,"return")
			check(s.chips==cash-Places.FEES19[i]+(Places.PRIZES19[i] if p else 0),"single payment")
		check(not Places.wave19(arena) and arena.advance() and s.lane==lane and s.stage==stage+1,"arena exit")

func _initialize()->void:
	if "--qa" not in OS.get_cmdline_user_args():quit(1);return
	verify_rooms()
	print("Rooms19 ",checks," checks, ",bad," failures")
	quit(int(bad>0))
