extends SceneTree
const Drills=preload("res://scripts/core/drills20.gd")
const Run=preload("res://scripts/core/run.gd")
var checks:=0
var bad:=0

func verify(ok:bool,what:String)->void:
	checks+=1
	if not ok:
		print("FAIL ",what)
		bad+=1

func _initialize()->void:
	for i in Drills.ROSTER.size():
		var game:=Drills.deal(i)
		var art:String=Drills.ROSTER[i]
		var copy:=game.s.duplicate(true)
		var first:=game.forecast()
		verify(game.choosing() and game.s.route.art==art,art+" ready")
		verify(not Drills.solved(art,first),art+" needs action")
		verify(Drills.deal(i).s==copy,art+" repeatable")
		match art:
			"boss1","boss2","boss3","boss4","winter17","oracle17":
				var slot:int={"boss1":2,"boss2":4,"boss3":3,"boss4":1,"winter17":0,"oracle17":4}[art]
				verify(game.power(1,slot),art+" craft")
			"pack","sappers":verify(game.tactic("target",0),art+" support")
			"medics":verify(game.tactic("target",1),art+" guard")
		var before:=game.s.duplicate(true)
		var hit:=game.forecast()
		verify(Drills.solved(art,hit),art+" goal "+str(hit))
		verify(game.s==before and before.streams==copy.streams,art+" planning is pure")
		var shot:=Run.new("",0,before.duplicate(true))
		verify(shot.bank() and shot.last.attack==hit and game.s==before,art+" isolated strike")
	print("Drills20 ",checks," checks, ",bad," failures")
	quit(int(bad>0))
