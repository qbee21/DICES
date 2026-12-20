extends SceneTree
const Clash=preload("res://scripts/ui/clash20.gd")
const Finish=Clash.Finish
const Foley=Finish.Foley
var checks:=0
var bad:=0

func verify(ok:bool,what:String)->void:
	checks+=1
	if not ok:
		if bad<5:print("FAIL ",what)
		bad+=1

func timing()->void:
	var old:={"hp":[80.,20.]}
	var hit:={"hp":[0.,0.],"damage":149.,"hand":2}
	verify(not Finish.overkill(old,hit),"exact threshold")
	hit.damage=150.
	verify(Finish.overkill(old,hit),"pack total")
	verify(Finish.duration(.42,0,"pack",old,hit)>.42,"normal")
	verify(Finish.duration(.19,1,"pack",old,hit)==.19,"fast")
	verify(Finish.duration(.42,0,"pack",old,hit,false)==.42,"particles off")
	verify(Finish.duration(0.,3,"boss1",old,hit)==0.,"reduced")
	hit.damage=100.
	verify(Finish.duration(1.06,3,"boss1",old,hit)>1.06,"boss")
	hit.hp[1]=1.
	verify(not Finish.dramatic("boss1",old,hit),"still alive")
	var last:=0.
	for i in 101:
		var t:=i*.01
		var beat:=Finish.clock(t)
		verify(beat>=last and beat<=1. and (t>=.32 or beat==t),"clock")
		verify(Finish.arc(t,4.,-2.)>=-2.,"floor")
		last=beat
	verify(is_equal_approx(last,1.),"end")
	var huge:=Finish.P.from_log(63.)
	verify(Finish.overkill({"hp":[huge]},{"hand":7,"hp":[0.],"damage":Finish.P.mul(huge,2.)}),"encoded points")

func audio()->void:
	var f:=Foley.new()
	var seen:=[]
	for i in 3:
		var clip:=f.fracture(i)
		var data:=clip.data
		var peak:=0
		for j in range(0,data.size(),2):peak=maxi(peak,absi(data.decode_s16(j)))
		verify(data.decode_s16(0)==0 and data.decode_s16(data.size()-2)==0,"silent ends")
		verify(peak>400 and peak<=7900 and clip==f.fracture(i),"level, cache")
		verify(data not in seen,"different textures")
		seen.append(data)
	verify(Finish.break_kind("winter17",0,false)==Foley.Break.ICE,"ice")
	verify(Finish.break_kind("pack",1,true)==Foley.Break.METAL,"guard")
	verify(Finish.break_kind("pack",0,true)==Foley.Break.WOOD,"thief")

func revival()->void:
	var old:={"pick":0,"hp":[100.],"block":0.,"second":false,"turn":1}
	var hit:={"hand":2,"hp":[25.],"damage":150.,"heal":0.,"effect":"","tax":0,"block":0.,"second":false,"pierce":false,"revived21":0}
	var fx:=Clash.new()
	fx.plan(old,hit,"warden14",true,true)
	verify(fx.actors[0].revived and not fx.actors[0].dead and fx.actors[0].restore==25.,"immortal")
	verify(fx.break_kind<0 and not fx.slow_finish,"no false finisher")
	fx.free()
	old.hp=[50.,0.]
	hit.hp=[42.,25.]
	hit.damage=8.
	hit.revived21=1
	hit.heal=25.
	fx=Clash.new()
	fx.plan(old,hit,"necro21",false,true)
	verify(fx.actors[1].alive and fx.actors[1].absent and fx.actors[1].restore==25.,"returning ally")
	verify(Finish.rise(.0,true)==0. and Finish.rise(.85,true)==1.,"rise")
	fx.free()

func fracture()->void:
	var pawn:=Node3D.new()
	var group:=MultiMeshInstance3D.new()
	var original:=MultiMesh.new()
	original.transform_format=MultiMesh.TRANSFORM_3D
	original.mesh=BoxMesh.new()
	original.instance_count=1
	original.set_instance_transform(0,Transform3D(Basis.from_scale(Vector3.ONE*2.),Vector3.ZERO))
	group.multimesh=original
	pawn.add_child(group)
	var fist:=Node3D.new()
	pawn.add_child(fist)
	var burst:=Finish.new()
	burst.split(pawn,false,true)
	verify(group.multimesh!=original and burst.chunks.size()>1,"independent batch")
	burst.pose(.44)
	verify(fist.transform!=Transform3D.IDENTITY,"tumble")
	burst.reset()
	verify(group.multimesh==original and fist.transform==Transform3D.IDENTITY and burst.chunks.is_empty(),"skip restores parts")
	pawn.free()

func _initialize()->void:
	timing()
	audio()
	revival()
	fracture()
	print("Finish21 ",checks," checks, ",bad," failures")
	quit(int(bad>0))
