extends SceneTree
const Run=preload("res://scripts/core/run.gd")
const Save=preload("res://scripts/core/storage.gd")
const M=Run.M
const C=Run.Combat
const R=Run.R
var checks:=0
var bad:=0

func expect(ok:bool,msg:String)->void:
	checks+=1
	if not ok:
		bad+=1
		if bad<20:print("FAIL ",msg)

func game(depth:int,kind:String,items:Array=[])->Run:
	var r:=Run.new("TACTICS")
	var s:=r.s
	s.stage=depth
	s.active=items
	for i in s.map[depth-1].size():
		if s.map[depth-1][i].type==kind:
			expect(r.start(i),"enter "+kind)
			break
	return r

func _initialize()->void:
	for i in range(1,Run.Builds.LAST+1):
		var example:Array=Run.D.items["r"+str(i)].example
		expect(example.size()==2 and example[0] and example[1],"bilingual relic %d"%i)
	for depth in [1,3]:
		for i in 3:
			var r:=game(depth,"cache")
			var s:=r.s
			var h:=M.cache_hand(s,i)
			var old:int=s.levels[h]
			var seed_before:Dictionary=s.streams.duplicate()
			expect(M.buy(s,i) and s.goods[i].claimed and s.goods[i].id in s.active,"take free")
			expect(not M.buy(s,(i+1)%3) and not M.buy(s,i) and s.levels[h]==old+1,"one upgrade only")
			expect(s.streams==seed_before,"take without redraw")
	var full:=game(3,"cache",[1,2,3,4,5])
	full.s.reserve=[6,7,8]
	var before:=full.s.duplicate(true)
	expect(not M.buy(full.s,0) and full.s==before,"no room leaves choice open")
	for depth in [5,10,15,20]:
		var r:=game(depth,"boss")
		var s:=r.s
		expect(not r.can_exchange() and not r.exchange(0),"no exchange before rolling")
		r.roll(false,[5,5,1,3,0])
		r.toggle(2)
		expect(not r.exchange(2) and not r.exchange(0) and not r.exchange(5),"held, identical and outside")
		r.toggle(2)
		before=s.duplicate(true)
		var prev:=r.preview.duplicate(true)
		var pick:=r.exchange_preview(2)
		for j in 5:r.exchange_preview(j)
		expect(before==s and prev==r.preview and pick.hand.id==4,"pure simulation")
		expect(r.exchange(2) and s.values==[6,6,6,4,1] and s.fight.cast[0]==2 and s.fight.aim==6,"trade")
		expect(s.faces==before.faces and s.streams==before.streams and r.forecast()==pick.hit,"real attack matches")
		expect(not r.can_exchange() and not r.exchange(3),"one per fight")
		var name:="qa9-boss-"+str(Time.get_ticks_usec())
		expect(Save.save(name,s),"write")
		var copy:=Run.new("",0,Save.read(name))
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Save.prefix+name))
		expect(not copy.can_exchange() and copy.forecast()==pick.hit,"resume")
		copy.bank()
		r.bank()
		expect(copy.s==s and not r.can_exchange(),"same reply after load")
	var med:=game(3,"pack")
	var m:=med.s
	expect(m.route.art=="medics" and not med.can_exchange(),"medic pair")
	med.tactic("target",1)
	med.roll(false,[3,3,3,1,5])
	before=m.duplicate(true)
	var hit:=med.forecast()
	expect(hit.heal==45 and hit.bank==267 and not hit.loss and m==before,"healing forecast")
	m.fight.stun=true
	expect(not med.forecast().heal and not med.forecast().block,"stun")
	m.fight.stun=false
	expect(C.preview(m,250.0,med.preview).hp[1]==0 and not C.preview(m,250.0,med.preview).heal,"no revival")
	med.bank()
	expect(m.fight.hp==hit.hp and m.bank==hit.bank and m.fight.hp[0]+m.fight.hp[1]==m.target-m.bank,"HP and bank")
	med.bust()
	expect(m.fight.hp==hit.hp and m.bank==hit.bank,"miss is not a heal")
	var sap:=game(4,"pack")
	var f:Dictionary=sap.s.fight
	expect(sap.s.route.art=="sappers" and sap.forecast().block==45,"first shield")
	f.turn=1
	expect(sap.forecast().block==162,"second shield")
	expect(C.preview(sap.s,200.0,{}).block==45,"cancel bomb by killing sapper")
	sap.s.tries=1
	expect(not sap.forecast().block,"no final reply")
	print("V9 ",checks," checks, ",bad," failures")
	quit(int(bad>0))
