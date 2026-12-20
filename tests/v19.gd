extends SceneTree
const Run=preload("res://scripts/core/run.gd")
const Forge=Run.Forge19
var checks:=0
var bad:=0

func check(ok:bool,what:String)->void:
	checks+=1
	if not ok:
		bad+=1
		print("FAIL ",what)

func game()->Run:
	var r:=Run.new("TACTICS")
	check(r.start(0),"start")
	for i in 5:r.s.dice[i].trait_id=[1,3,7,10,21][i]
	check(r.roll(false,[5,5,5,1,2]),"triple")
	return r

func test_powers()->void:
	for group in range(1,6):
		var r:=game()
		var s:=r.s
		var copy:=s.duplicate(true)
		var proposal:=r.power_preview(group,3)
		check(proposal and proposal.values[3]==[0,3,6,5,5,1][group],"power result")
		check(s==copy and r.power_preview(group,3)==proposal,"pure preview")
		for invalid in [-1,5,7]:check(not r.power(group,invalid),"invalid slot")
		check(r.toggle(3) and not r.power(group,3) and r.toggle(3),"held")
		s.locked=8
		check(not r.power(group,3),"locked")
		s.locked=0
		s.fight.effect="ice17"
		s.fight.marked=3
		check(not r.power(group,3),"iced")
		s.fight=copy.fight.duplicate(true)
		check(r.power(group,3) and s.values==proposal.values and r.preview==proposal.hand,"apply")
		check(s.streams==copy.streams and s.faces==copy.faces and r.forecast()==proposal.hit,"forecast")
		check(not r.power(group,2) and s.charge19==0 and s.stats.skills19[group]==1,"once per chapter")
		var loaded:=Run.new("",0,bytes_to_var(var_to_bytes(s)))
		check(loaded.preview==r.preview and not loaded.power(group,3),"persist")
		check(loaded.bank() and loaded.last.attack==proposal.hit,"settle once")
		check(loaded.s.stats.top19.size()==1 and loaded.s.stats.top19[0].damage==proposal.hit.damage,"top")
	var r:=game()
	var s:=r.s
	s.rule=7
	check(not r.power(2,3) and s.charge19==1,"disabled materials")
	s.rule=0
	check(r.power_preview(2,3).hand.id==7,"triple to four")
	s.dice[1].trait_id=0
	check(not r.power(2,3),"no source")
	s.dice[1].trait_id=3
	check(r.power(2,3),"magnet")
	s.target=1
	check(r.bank() and not s.charge19,"charge stays used")
	s.stage=5
	s.phase="map"
	s.lane=0
	check(r.start(0) and s.charge19==0,"no early refill")
	check(r.roll(false,[0,0,0,0,0]) and r.bank() and s.charge19==1,"boss refill")
	s.stats.top19.clear()
	for amount in [8,2,7,1,4,9,10,8]:Run.Actions19.record(s,r.last.preview,amount)
	check(s.stats.top19.size()==5 and s.stats.top19[0].damage==10 and s.stats.top19[4].damage==7,"bounded ranking")

func test_forge()->void:
	for place in ["forge","grandforge"]:
		var s:=game().s
		Run.Rooms.enter(s,place)
		var copy:=s.duplicate(true)
		for op in 4:
			var list:=Forge.options(s,op)
			check(list.size()==(3 if place=="forge" or op==3 else 5),"variety")
			for i in list.size():
				check(list.count(list[i])==1,"distinct")
				var preview:=Forge.compare(s,op,2,4,i)
				check(s==copy,"read only")
				if not preview:continue
				var fresh:Dictionary=bytes_to_var(var_to_bytes(s))
				check(Forge.apply(fresh,op,2,4,i) and fresh==preview,"exact comparison")
				check(fresh.stats.forged19==1 and not Forge.apply(fresh,op,2,4,i),"one operation")
		check(not Forge.apply(s,0,-1,0,0) and not Forge.apply(s,0,2,0,9),"invalid")
		s.dice[0].fused=12
		s.dice[0].etch[3]=9
		check(not Forge.compare(s,3,0,3,2),"no orphan fused trait")
		check(Forge.compare(s,3,0,3,0).dice[0].fused==0,"remove secondary")
		check(Forge.compare(s,3,0,3,1).dice[0].etch[3]==0,"erase mark")
		check(Forge.compare(s,3,4,3,2).dice[4].trait_id==0,"remove primary")

func test_visit()->void:
	var r:=Run.new("SAMPLE")
	var s:=r.s
	check(r.start(0) and Run.Rooms.detour19(s),"alchemist route")
	check(r.roll(false,[0,0,0,0,0]) and r.bank(),"win")
	while s.phase!="room" and s.stage==1:
		if not r.advance():break
	check(s.free=="alchemist19" and Run.Rooms.can_visit19(s),"open")
	s.chips=2
	check(not Run.Rooms.visit19(s) and s.chips==2,"no credit")
	s.chips=11
	check(Run.Rooms.visit19(s) and s.chips==8 and s.phase=="shop" and not s.free,"pay")
	check(not Run.Rooms.visit19(s) and r.advance() and s.stage==2,"no loop")

func test_migration()->void:
	if "--qa" not in OS.get_cmdline_user_args():return
	var store:=preload("res://scripts/core/storage.gd")
	var base:="user://qa19_migration_v"
	store.prefix=base+"18_"
	var profile:={"version":18,"wins":5,"history":[{"key":"FROM18"}],"prefs":{"scale":1.1}}
	check(store.save("profile.dat",profile) and store.save("run.dat",{"version":18,"stage":7}),"mock 18")
	var migrated:=store.legacy_profile(base)
	check(migrated.version==int(Run.D.balance.version) and migrated.history[0].key=="FROM18" and migrated.prefs.scale==1.1,"profile import")
	check(store.read_file(base+"18_profile.dat",18)==profile and not store.read("run.dat"),"preserve 18, no run import")
	store.prefix="user://qa19_migration_"
	check(store.save("profile.dat",migrated) and store.read("profile.dat")==migrated,"store 19")

func _initialize()->void:
	test_migration()
	test_powers()
	test_forge()
	test_visit()
	print("V19 ",checks," checks, ",bad," failures")
	quit(int(bad>0))
