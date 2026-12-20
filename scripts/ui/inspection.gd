extends "res://scripts/ui/arena.gd"

const Lens=preload("res://scripts/ui/die_lens.gd")
const Preview=preload("res://scripts/core/die_preview.gd")
const PAPER=[Color("f6dfb4"),Color("e4b580"),Color("ffcc74"),Color("77e3cf"),Color("ff8c72"),Color("c7a2ff")]
var lens:Lens
var lens_die:=0
var lens_face:=0
var lens_mark:=0
var lens_zoom:=1.
var lens_after:=true
var lens_copy:Dictionary={}
var rotate_from:Variant=null

func inspect_die(which:int,preview:Dictionary={})->void:
	lens_copy=preview
	lens_after=true
	lens_die=clampi(which,0,4)
	lens_face=fi if preview else rolled_side(lens_die)
	lens_zoom=1.
	rotate_from=null

func rolled_side(i:int)->int:
	return s.faces[i] if r and r.choosing() and i<s.faces.size() else 0

func switch_die(which:int)->void:
	if page=="gallery18":
		lens_die=posmod(which,25)
	else:
		lens_die=posmod(which,5)
		lens_face=rolled_side(lens_die)
	if is_instance_valid(lens):lens_zoom=lens.zoom
	rotate_from=null

func sample_state()->Dictionary:
	var die:=D.die(0)
	die.trait_id=lens_die+1
	die.etch[lens_face]=lens_mark
	return {"dice":[die],"rule":0,"cost":[0,0,0,0,0,0,0],"plus":[0,0,0,0,0,0,0]}

func display_name18(d:Dictionary)->String:
	return item("m"+str(d.trait_id)) if d.trait_id else t("plain")

func choose_face18(i:int)->void:
	if is_instance_valid(lens) and lens.body:
		rotate_from=lens.body.basis
		lens_zoom=lens.zoom
	lens_face=i

func dice_page()->void:
	var gallery:=page=="gallery18"
	var compare:=not gallery and not lens_copy.is_empty()
	var data:=sample_state() if gallery else (lens_copy if compare and lens_after else s)
	var which:=0 if gallery else lens_die
	var die:Dictionary=data.dice[which]
	var group:=S.family(die.trait_id)
	var accent:Color=PAPER[group]
	var faces:=Preview.sides(data,which)
	var side:=Preview.details(data,which,lens_face)
	var primary:="m"+str(die.trait_id)
	var mark:="f"+str(side.mark)
	var caption:=t("gallery18" if gallery else "examine")
	header(caption,true,false,768)
	if compare:
		for i in 2:
			button(t("next18" if i else "prev18"),1125+i*224,38,208,65,"after18",bool(i),MINT if lens_after==bool(i) else TEAL,true,26)
	elif not gallery:
		button(t("gallery18"),1166,40,405,63,"gallery18",maxi(0,die.trait_id-1),TEAL,true,25)
	else:
		label("%02d   /   25"%(lens_die+1),1270,42,283,66,34,accent,2)

	# Large inspection stage. Dragging and zoom exist only in the presentation layer.
	panel(62,145,724,699,Color("0c2828"),TEAL,26,9)
	panel(78,161,692,667,Color("0c2425"),Color(accent,.24),20)
	lens=Lens.new()
	put(lens,85,188,678,582)
	lens.setup(die,faces,prefs.materials,not prefs.reduced and prefs.speed!=2,prefs.reflections,lens_face,accent,lens_zoom,prefs.tray3d)
	lens.picked.connect(func(f:int):dispatch("lens_face",f))
	if prefs.tray3d and rotate_from is Basis:
		lens.body.basis=rotate_from
		lens.look(lens_face)
	rotate_from=null
	if not prefs.tray3d:
		var flat:=pic("d"+str(side.value),251,299,345,345)
		apply_flat18(flat,die.trait_id,side.mark)
		if side.mark:pic(mark,490,297,120,120)
	label(t("sample18") if gallery else t("die")+"  %02d"%(which+1),108,177,308,46,26,accent,0)
	if not gallery and r.choosing() and which<s.values.size():
		var roll:=t("rollname18")+"   "+str(r.preview.resolved[which])
		label(roll,460,177,278,46,24,SUN,2)
	if prefs.tray3d:
		for j in 2:button("−" if not j else "+",104+582*j,682,58,56,"zoom18",-.1 if not j else .1,TEAL,true,31)
	label(t("lens18" if prefs.tray3d else "lens2d18"),94,765,662,47,24,LOW,1,true)

	panel(812,145,1045,225,PANEL,TEAL,23,6)
	pic(primary if die.trait_id else "d"+str(side.value),844,179,128,128)
	label(display_name18(die),1006,162,537,67,43,CREAM,0)
	panel(1564,175,261,43,INK,Color(accent,.52),14)
	label(t("fam18"+str(group)).to_upper(),1572,175,245,43,23,accent)
	var desc:=item(primary,"desc") if die.trait_id else t("nomod18")
	label(desc,1006,229,811,72,26,LOW,0,true,true)
	if die.fused:
		var extra:="m"+str(die.fused)
		var fused:=label("+  "+item(extra)+"   ·   "+item(extra,"desc"),845,302,975,62,23,SUN,0,true,true)
		tip(fused,info(extra))
	else:
		var name:=t("res18")
		var group_count:=0
		if group:
			for d in data.dice:
				if group==S.family(d.trait_id):group_count+=1
		if data.rule==7:name=t("muted18")
		elif group and not gallery:name+="     /     "+t("set18")+"  "+str(group_count)
		var hint:=label(name,847,308,425,42,23,accent,0)
		tip(hint,t("res19"+str(group)) if group else t("reshelp18"))
		if data.rule!=7:
			for n in range(2,6):
				var match_color:=MINT if group_count==n else LOW
				var part:=label(str(n)+"  ×"+form(S.resonance_factor(n)),1271+(n-2)*140,308,132,42,23,match_color)
				part.add_theme_stylebox_override("normal",skin(INK,match_color if group_count==n else Color.TRANSPARENT,10))
				tip(part,t("res19"+str(group)) if group and n>=3 else t("reshelp18"))

	panel(812,391,1045,453,DIM,TEAL,23,6)
	label(t("detail18"),845,402,349,56,31,CREAM,0)
	label(t("facehint18" if prefs.tray3d else "lens2d18"),1220,409,599,42,23,LOW,2,true)
	for j in 6:
		var x:=845+j*165
		var hot:=j==lens_face
		var b:=button("",x,469,148,136,"lens_face",j,TEAL)
		b.add_theme_stylebox_override("normal",skin(Color("32483a") if hot else INK,accent if hot else TEAL,16,3))
		label(str(j+1),x+6,473,29,30,19,accent if hot else LOW)
		pic("d"+str(faces[j]),x+32,490,84,84)
		var etch:int=die.etch[j]
		if etch:pic("f"+str(etch),x+99,469,48,48)
		if hot:panel(x+47,591,54,5,accent)
	if side.mark:pic(mark,844,638,94,94)
	var x0:=950 if side.mark else 846
	label(t("face18")%(lens_face+1)+"   /   "+(item(mark) if side.mark else t("plain18")),x0,620,1480-x0,52,29,accent,0)
	label(item(mark,"desc") if side.mark else t("basehelp18"),x0,670,1477-x0,90,23,LOW,0,true,true)
	for i in 2:
		var x:=1500+166*i
		panel(x,630,152,119,INK)
		var what:=label(t("add18" if i else "pts18"),x+7,638,138,39,22,LOW)
		tip(what,t("basehelp18"))
		label("+"+str(side.extra if i else side.points),x+7,676,138,63,38,SUN if i else MINT)
	if gallery:
		button(t("facestamp18")+"    ·    "+(item(mark) if lens_mark else t("off"))+"   ›",847,766,968,53,"sample_mark",0,TEAL,true,23)
	else:
		var delta:="+%d"%int(die.points+die.growth)
		label(t("points18")+"   "+delta,848,769,403,49,25,CREAM,0)
		label(t("shortcut18"),1278,769,545,49,23,LOW,2,true)

	panel(62,869,724,152,PANEL,TEAL,20,6)
	var odds:=label(t("chance18"),86,879,362,49,26,CREAM,0)
	tip(odds,t("prob18"))
	label(t("rolls18"),420,879,332,49,22,LOW,2,true)
	for n in 6:
		var x:=88+114*n
		var count:=faces.count(n+1)
		pic("d"+str(n+1),x,941,44,44).modulate.a=1. if count else .35
		var pc:=String.num(100.*count/6.,1)+"%"
		var rate:=label(pc,x+45,933,65,56,21,MINT if count>1 else (CREAM if count else LOW))
		tip(rate,str(count)+" / 6   ·   "+t("prob18"))
		if count:panel(x,994,105.*count/6.,5,accent)
	if gallery:
		button("‹",816,888,100,112,"lens_die",lens_die-1,TEAL,true,46)
		button("›",1754,888,100,112,"lens_die",lens_die+1,TEAL,true,46)
		for j in 5:
			var id:=posmod(lens_die-2+j,25)
			var x:=934+j*162
			var a:=button("",x,878,151,131,"lens_die",id,MINT if j==2 else PANEL)
			pic("m"+str(id+1),x+36,887,77,77)
			label(item("m"+str(id+1)),x+6,966,139,36,21,INK if j==2 else CREAM)
			tip(a,info("m"+str(id+1)))
	else:
		for i in 5:
			var d:Dictionary=data.dice[i]
			var x:=814+i*211
			var bright:=which==i
			var icon:="m"+str(d.trait_id) if d.trait_id else "d"+str(i+1)
			var key:=button("",x,871,198,147,"lens_die",i,TEAL)
			key.add_theme_stylebox_override("normal",skin(PANEL if bright else DIM,accent if bright else TEAL,18,5))
			pic(icon,x+57,882,84,84)
			label(str(i+1),x+10,884,39,35,23,accent if bright else LOW)
			label(display_name18(d),x+9,962,180,48,24,CREAM if bright else LOW)
			tip(key,t("die")+" "+str(i+1)+"    /    "+str(Preview.sides(data,i)))

func apply_flat18(node:TextureRect,style:int,mark:int)->void:
	if not style and not mark:return
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://assets/shaders/die.gdshader")
	mat.set_shader_parameter("motion",0.)
	mat.set_shader_parameter("strength",.88)
	var col:=Color.from_hsv(fmod(style*.618+.07*mark,1.),.66,.99)
	mat.set_shader_parameter("pigment",Vector3(col.r,col.g,col.b))
	node.material=mat
