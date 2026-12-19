extends Node
const Run=preload("res://scripts/core/run.gd")
const M=preload("res://scripts/core/market.gd")
const R=preload("res://scripts/core/routes.gd")
const Bot=preload("res://tools/strategy.gd")

const names=["chips","relics","sell","slot","mods","face","roll","tries","bolts","saved","level","stage","challenges","difficulty","shop","endless","SEED","score","stats","uses"]
const defaults=["100","50","50","8","1 25","1 2 1","1 1 1 1 1","5","2","500","3","15","8","5","","","ALPHA","","8","1"]
var text:=""
var rows:TextEdit
var hint:=""

func draw_page(ui) -> void:
	ui.header("F3   /   "+ui.t("debug"))
	ui.input=ui.edit(text,112,150,1065,76)
	ui.input.text_changed.connect(func(v):text=v)
	ui.label("ID     /     1 … N",1210,152,580,67,30,ui.LOW)
	for i in names.size():
		var title:String=ui.t(names[i])+"   "+defaults[i]
		ui.button(title,110+i%4*430,261+int(i/4.0)*94,409,74,"debug_cmd",i,ui.TEAL,true,25)
	rows=TextEdit.new()
	rows.editable=false
	rows.wrap_mode=TextEdit.LINE_WRAPPING_BOUNDARY
	rows.text=hint if hint else str(ui.r.preview)
	rows.add_theme_font_size_override("font_size",24)
	ui.put(rows,110,751,1700,239)
	rows.mouse_filter=Control.MOUSE_FILTER_STOP

func execute(ui,i:int) -> void:
	if not OS.has_feature("debug"):return
	var line:=text.strip_edges() if text.strip_edges() else str(defaults[i])
	var args:=line.split(" ",false)
	var n:=clampi(int(args[0]),0,1000000000) if args else 0
	var s:Dictionary=ui.s
	if i==17:
		rows.text=JSON.stringify(ui.r.preview,"  ")
		return
	if i==18:
		var bot:=Bot.new()
		var result:=""
		for j in 8:
			var end:=bot.play(n,j)
			result+=str(bot.names[j],"  /  ",end.phase,"  /  ",end.stage,"\n")
		rows.text=result
		return
	if not s.debug:
		ui.s=s.duplicate(true)
		s=ui.s
		ui.r.s=s
	s.debug=true
	match i:
		0:s.chips=n
		1:M.give(s,n)
		2:
			s.active.erase(n)
			s.reserve.erase(n)
			s.owned.erase(n)
			s.slots=maxi(s.slots,s.active.size())
		3:s.slots=clampi(n,maxi(1,s.active.size()),8)
		4:
			if args.size()<2:return
			s.dice[clampi(n-1,0,4)].trait_id=clampi(int(args[1]),0,25)
		5:
			if args.size()<3:return
			s.dice[clampi(n-1,0,4)].faces[clampi(int(args[1])-1,0,5)]=clampi(int(args[2]),1,6)
		6:
			if args.size()!=5:return
			if s.phase!="round":
				s.phase="map"
				ui.r.start(0)
			ui.r.reset()
			s.state=Run.State.AwaitingRoll
			var indices:=[]
			for j in 5:
				var v:=clampi(int(args[j]),1,6)
				var f:int=s.dice[j].faces.find(v)
				if f<0:
					s.dice[j].faces[0]=v
					f=0
				indices.append(f)
			ui.r.roll(false,indices)
		7:s.tries=maxi(n,1)
		8:s.bolts=n%3
		9:s.bank=float(n)
		10:s.levels[clampi(n-1,0,8)]+=1
		11,15:
			s.lane=-1
			s.trail=[]
			s.stage=clampi(n,1,1000) if i==11 else 21
			s.endless=s.stage>20
			R.extend(s)
			s.phase="map"
			s.rule=0
			s.muted=0
			ui.r.reset()
		12:
			s.phase="map"
			s.lane=-1
			s.map[s.stage-1][0].type="elite"
			s.map[s.stage-1][0].challenge=clampi(n,1,10)
			s.map[s.stage-1][0].kind=2
			ui.r.start(0)
		13:s.diff=clampi(n-1,0,4)
		14:
			s.route=s.map[s.stage-1][0]
			M.generate(s)
		16:
			ui.r=Run.new(line,s.diff)
			ui.s=ui.r.s
			ui.s.debug=true
		19:
			if s.uses.size()<2:s.uses.append([clampi(n,1,8),3])
	ui.r.recalc()
	ui.changed()
