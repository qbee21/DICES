extends SceneTree
const Run=preload("res://scripts/core/run.gd")
const Save=preload("res://scripts/core/storage.gd")
const I=Run.Combat.Intents
var checks:=0
var bad:=0

func check(ok:bool,what:String)->void:
	checks+=1
	if not ok:
		bad+=1
		print("FAIL ",what)

func scenario(art:String,faces:Array=[1,1,2,3,5])->Run:
	var r:=Run.new("TACTIC21")
	var s:=r.s
	s.stage=20 if art=="boss4" else 9
	var kind:="boss" if art=="boss4" else ("pack" if art in ["necro21","pack"] else "fight")
	for node in s.map[s.stage-1]:
		if node.type==kind:
			var room:Dictionary=node.duplicate()
			room.art=art
			r.begin_fight19(room)
			break
	check(s.phase=="round" and r.roll(false,faces) and r.choosing(),art+" hand")
	return r

func commit(r:Run)->Dictionary:
	var copy:=r.s.duplicate(true)
	var hit:=r.forecast()
	for i in 3:check(r.forecast()==hit and copy==r.s,"forecast pure")
	check(r.bank() and r.last.attack==hit and r.s.bank==hit.bank,"actual equals forecast")
	check(r.s.fight.hp==hit.hp,"hp applied")
	return hit

func marks()->void:
	var r:=scenario("mage21")
	var hit:=commit(r)
	var a:int=hit.marked
	var b:int=hit.extra21
	check(a!=b and r.iced(a) and r.iced(b),"two ice marks")
	check(Save.save("ice.dat",r.s),"save frost")
	r=Run.new("",0,Save.read("ice.dat"))
	r.roll(false,[1,1,2,3,5])
	check(not r.toggle(a) and not r.toggle(b),"no holds")
	r.s.dice[0].trait_id=1
	check(not r.power_preview(1,a) and not r.power_preview(1,b),"no powers")
	check(r.toggle((a+1)%5) and r.roll(false,[1,1,2,3,5]) and r.choosing(),"valid reroll")
	check(not r.iced(a) and not r.iced(b),"ice melts")
	r=scenario("mage21",[4,4,0,2,3])
	check(r.forecast().interrupt21 and not r.forecast().effect,"five disrupts")
	r=scenario("chemist21")
	hit=commit(r)
	check(hit.effect=="poison21","poison")
	r.roll(false,[1,1,1,1,1])
	check(r.forecast().damage==floor(r.total()*.75),"scoring poison")
	r=scenario("chemist21",[2,2,2,4,5])
	check(r.forecast().interrupt21 and not r.forecast().effect,"triple disrupts")
	r=scenario("mage21")
	r.s.shield=true
	r.bust()
	check(not r.s.fight.effect,"no reply on protected miss")
	r.bust()
	check(r.s.fight.effect=="ice17" and r.s.fight.has("extra21"),"miss receives both marks")

func counters()->void:
	var r:=scenario("brute21")
	var first:=commit(r)
	r.roll(false,[1,1,2,3,5])
	check(first.block>0. and r.forecast().block==2.*first.block,"repeated rage")
	r.s.defer=r.s.target*.30
	check(not r.forecast().block and r.forecast().interrupt21,"strong hit")
	r=scenario("pack")
	check(r.forecast().tax==3,"later thief")
	r=scenario("pack",[1,1,2,2,5])
	check(r.forecast().tax==0 and r.forecast().interrupt21,"two pairs")
	r=scenario("boss4")
	commit(r)
	r.roll(false,[1,1,2,3,5])
	check(r.forecast().copy21==floor(.05*r.s.target),"mirror repeats")
	r.s.values=[2,2,2,3,6]
	r.recalc()
	check(r.forecast().interrupt21 and not r.forecast().has("copy21"),"mirror disrupted")
	r=scenario("necro21")
	r.tactic("target",1)
	r.s.defer=r.s.target*.41
	var raised:=commit(r)
	check(raised.revived21==1 and raised.hp[1]==floor(r.s.fight.maxhp[1]*.25),"guard returns")
	check(raised.hp[0]+raised.hp[1]+raised.bank==r.s.target,"account for revive")
	check(Save.save("necro.dat",r.s),"save revival")
	r=Run.new("",0,Save.read("necro.dat"))
	r.roll(false,[1,1,2,3,5])
	r.s.defer=r.s.fight.hp[1]
	var second:=commit(r)
	check(not second.hp[1] and not second.has("revived21"),"only one revival")
	r=scenario("necro21")
	r.s.defer=r.s.target*.32
	check(r.forecast().interrupt21 and not r.forecast().hp[0],"defeat necromancer first")
	for kind in I.SOLO+["necro21","pack","boss4"]:
		r=scenario(kind)
		r.s.tries=1
		var final:=r.forecast()
		check(not final.effect and not final.tax and not final.block and not final.has("move21"),kind+" last turn")
		r.s.tries=3
		r.s.defer=r.s.target*2.
		check(not r.forecast().has("move21") and not r.forecast().hp.max(),"no postmortem")

func _initialize()->void:
	if "--qa" not in OS.get_cmdline_user_args():quit(1);return
	Save.prefix="user://qa21_intents_"
	var r:=Run.new("INTENTS")
	check(r.s.map==Run.new("INTENTS").s.map,"repeatable")
	var ids:={}
	for row in r.s.map:
		for node in row:ids[node.art]=true
	for art in I.SOLO+["necro21"]:check(art in ids,art+" on map")
	check(absf(Run.P.exponent(Run.P.mul(Run.P.from_log(39.),.25))-log(.25)/log(10.)-39.)<.00001,"fractional HP in endless")
	marks()
	counters()
	print("Intents21 ",checks," checks, ",bad," failures")
	quit(int(bad>0))
