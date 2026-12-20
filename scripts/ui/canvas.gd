extends Control
const Run=preload("res://scripts/core/run.gd")
const D=preload("res://scripts/core/data.gd")
const S=preload("res://scripts/core/scoring.gd")
const M=preload("res://scripts/core/market.gd")
const R=preload("res://scripts/core/routes.gd")
const P=preload("res://scripts/core/numbers.gd")
const Save=preload("res://scripts/core/storage.gd")
const HEAD=preload("res://assets/fonts/russoone.ttf")
const TEXT=preload("res://assets/fonts/rubik.ttf")
const INK=Color("0a201f")
const SUN=Color("f7c263")
const CREAM=Color("fff0d3")
const MINT=Color("80e4b7")
const LOW=Color("adc7bb")
const RED=Color("ff856b")
const BLUE=Color("7fc7ff")
const PANEL=Color("183835")
const TEAL=Color("28514b")
const TIER=[LOW,MINT,BLUE,Color("d3a6ff"),SUN]
const DIM=Color("122d2b")
const HANDS=[[1],[5],[2,2],[2,2,4,4],[3,3,3],[1,2,3,4,5],[2,2,3,3,3],[4,4,4,4],[6,6,6,6,6]]
var words: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://localization/text.json"))
var profile: Dictionary={"version":int(D.balance.version),"unlocked":0,"history":[],"found":[],"wins":0,"runs":0,"best":0.0}
var prefs: Dictionary={"materials":2,"reflections":true,"tray3d":true,"lang":0,"look":0,"master":80,"sound":85,"music":25,"speed":0,"reduced":false,"grain":true,"crt":true,"chroma":false,"shake":true,"particles":true,"flash":true,"mode":0,"size":0,"vsync":true,"fps":120,"scale":1.0,"keys":{"roll":KEY_SPACE,"bank":KEY_ENTER,"hot":KEY_H,"combos":KEY_C,"dice":KEY_I,"map":KEY_M}}
var page:="menu"
var stack: Array=[]
var r: Run
var s: Dictionary={}
var layer: Control
var busy:=false
var tutorial:=-1
var tab:=0
var offset:=0
var di:=0
var fi:=0
var value:=1
var hand:=2
var choice:=0
var index:=0
var selected:=""
var diff:=0
var seed_text:=""
var buttons: Array=[]
var die_nodes: Array=[]
var item_nodes: Dictionary={}
var cached: Dictionary={}
var notice: Label
var rebind:=""
var sounds: Node
var restored: Dictionary={}
var debug_text:=""
var dbg: Node
var tutorial_game: Run
var error:=""
var last_time:=0
var drag: Dictionary={}
var ghost: TextureRect
var tooltip: Panel
var tiptext: Label
var input: LineEdit

# Keep the layout fixed until the committed hit finishes animating.
var moon_active:=false
func moon_table()->bool:
	return moon_active

func t(key: String) -> String:
	return words[key][prefs.lang] if key in words else key

func item(key: String,field: String="name") -> String:
	return D.items[key][field][prefs.lang]

func rarity(key:String)->String:
	if D.items[key].get("cursed",false):return t("curse13")
	return t("trophy12" if D.items[key].get("trophy",false) else "rar"+str(int(D.items[key].tier)))

func info(key: String) -> String:
	var rank:=""
	if key.begins_with("r") and s and s.ranks.has(int(key.substr(1))):
		rank="  +%d%%"%Run.Builds.bonus(s,int(key.substr(1)))
	return item(key)+rank+"   /   "+rarity(key)+"\n"+item(key,"desc")

func form(v: float) -> String: return P.fmt(v)

const Hall=preload("res://scripts/ui/hall.gd")
const HallScene=preload("res://scenes/hall.tscn")
var hall:Hall
var hall_view:SubViewport
var hall_image:TextureRect

func put(node: Control,x: float,y: float,w: float,h: float) -> void:
	layer.add_child(node)
	node.position=Vector2(x,y)
	node.size=Vector2(w,h)
	node.mouse_filter=Control.MOUSE_FILTER_IGNORE

func skin(bg: Color,border: Color=Color.TRANSPARENT,rad: int=16,shadow: int=0) -> StyleBoxFlat:
	var st:=StyleBoxFlat.new()
	st.bg_color=bg
	st.set_corner_radius_all(rad)
	if border.a>0:
		st.border_color=border
		st.set_border_width_all(3)
	if shadow>0:
		st.shadow_color=Color(0.01,0.055,0.05,0.75)
		st.shadow_size=3
		st.shadow_offset=Vector2(0,shadow)
	return st

func panel(x:float,y:float,w:float,h:float,bg:Color=PANEL,border:Color=Color.TRANSPARENT,rad:int=16,shadow:int=0) -> Panel:
	var n:=Panel.new()
	n.add_theme_stylebox_override("panel",skin(bg,border,rad,shadow))
	put(n,x,y,w,h)
	return n

func fit(font: Font,txt: String,sz:int,w:float) -> int:
	var actual:=int(sz*float(prefs.scale))
	var width:=font.get_string_size(txt,HORIZONTAL_ALIGNMENT_LEFT,-1,actual).x
	if width>w and width>0: actual=maxi(13,int(actual*w/width))
	return actual

func label(txt:String,x:float,y:float,w:float,h:float,sz:int=32,col:Color=CREAM,align:int=1,body:bool=false,wrap:bool=false) -> Label:
	var n:=Label.new()
	var font:=TEXT if body else HEAD
	n.add_theme_font_override("font",font)
	var actual:=int(sz*prefs.scale) if wrap else fit(font,txt,sz,w-4)
	if wrap:
		while actual>16 and font.get_multiline_string_size(txt,HORIZONTAL_ALIGNMENT_LEFT,w-4,actual).y>h-3:
			actual-=1
	n.add_theme_font_size_override("font_size",actual)
	n.add_theme_color_override("font_color",col)
	n.horizontal_alignment=align as HorizontalAlignment
	n.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	if wrap: n.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	n.text=txt
	n.clip_text=true
	put(n,x,y,w,h)
	return n

func pic(asset:String,x:float,y:float,w:float,h:float) -> TextureRect:
	var n:=TextureRect.new()
	var path:="res://assets/"+(asset if "/" in asset else "icons/"+asset)+".svg"
	if not cached.has(path): cached[path]=load(path)
	n.texture=cached[path]
	n.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	n.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	put(n,x,y,w,h)
	n.pivot_offset=n.size/2
	return n

func tip(n: Control,txt:String) -> void:
	n.mouse_filter=Control.MOUSE_FILTER_STOP
	n.mouse_entered.connect(show_tip.bind(n,txt))
	n.mouse_exited.connect(hide_tip)

func show_tip(n:Control,txt:String) -> void:
	if not is_instance_valid(tooltip) or not n.is_inside_tree() or busy: return
	tiptext.text=txt
	var font_size:=int(24*prefs.scale)
	tiptext.add_theme_font_size_override("font_size",font_size)
	while font_size>16 and tiptext.get_visible_line_count()<tiptext.get_line_count():
		font_size-=1
		tiptext.add_theme_font_size_override("font_size",font_size)
	tooltip.position=Vector2(clampf(n.position.x+n.size.x*0.5-240,30,1400),n.position.y+n.size.y+14 if n.position.y<790 else n.position.y-186)
	if n.has_meta("relic_help") and n.position.y>210:tooltip.position.y=n.position.y-186
	tooltip.show()

func hide_tip() -> void:
	if is_instance_valid(tooltip): tooltip.hide()

func button(txt:String,x:float,y:float,w:float,h:float,key:String,arg:Variant=0,color:Color=TEAL,enabled:bool=true,sz:int=29) -> Button:
	var n:=Button.new()
	n.text=txt
	n.add_theme_font_override("font",HEAD)
	n.add_theme_font_size_override("font_size",fit(HEAD,txt,sz,w-34))
	for state in ["normal","hover","pressed","disabled","focus"]:
		var bg:=color
		var edge:=Color.TRANSPARENT
		match state:
			"hover":
				bg=color.lightened(0.1)
				edge=CREAM
			"pressed": bg=color.darkened(0.12)
			"disabled": bg=Color("203b39")
			"focus":
				bg=Color.TRANSPARENT
				edge=SUN
		n.add_theme_stylebox_override(state,skin(bg,edge,13,0 if state in ["focus","pressed"] else 6))
	var fg:=INK if color.get_luminance()>0.32 else CREAM
	for state in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]: n.add_theme_color_override(state,fg)
	n.add_theme_color_override("font_disabled_color",Color("748e83"))
	n.disabled=not enabled
	put(n,x,y,w,h)
	n.mouse_filter=Control.MOUSE_FILTER_STOP
	n.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND if enabled else Control.CURSOR_ARROW
	n.pressed.connect(dispatch.bind(key,arg))
	if enabled: buttons.append(n)
	return n

func edit(txt:String,x:float,y:float,w:float,h:float) -> LineEdit:
	var box:=LineEdit.new()
	box.text=txt
	box.alignment=HORIZONTAL_ALIGNMENT_CENTER
	box.add_theme_font_override("font",HEAD)
	box.add_theme_font_size_override("font_size",32)
	box.add_theme_stylebox_override("normal",skin(INK,TEAL))
	box.add_theme_stylebox_override("focus",skin(INK,SUN))
	box.max_length=64
	put(box,x,y,w,h)
	box.mouse_filter=Control.MOUSE_FILTER_STOP
	return box

func header(title:String,back:bool=true,money:bool=false,title_width:int=1110) -> void:
	pic("textures/logo",52,20,280,106)
	label(title.to_upper(),369,33,title_width,81,52,CREAM,0)
	if back: button("‹   "+t("back"),1610,41,240,64,"back")
	if money: chips(1575 if not back else 1340,43)

func chips(x:float,y:float) -> void:
	panel(x,y,204,62,INK)
	pic("chip",x+8,y+5,54,54)
	label(str(s.chips),x+68,y,125,62,35,SUN)

func relic_help(key:String,x:float,y:float)->void:
	var info_icon:=label("i",x,y,48,48,30,CREAM)
	info_icon.add_theme_stylebox_override("normal",skin(INK,TIER[int(D.items[key].tier)],24))
	info_icon.set_meta("relic_help",key)
	info_icon.mouse_default_cursor_shape=Control.CURSOR_HELP
	tip(info_icon,item(key)+"\n"+item(key,"example"))

func item_card(key:String,x:float,y:float,w:float,h:float,training:int=-1,banner:String="") -> void:
	var tier:=int(D.items[key].tier)
	var col:Color=RED if D.items[key].get("cursed",false) else (MINT if banner else TIER[tier])
	panel(x,y,w,h,PANEL,col,20,7)
	if D.items[key].has("example"):relic_help(key,x+w-62,y+14)
	pic(key,x+w/2-70,y+22,140,140)
	label((banner if banner else rarity(key)).to_upper(),x+12,y+175,w-24,36,21,col)
	label(item(key),x+14,y+220,w-28,46,32)
	if training>=0:
		label(item(key,"desc"),x+16,y+267,w-32,h-332,23,LOW,1,true,true)
		panel(x+16,y+h-59,w-32,44,INK)
		label(t("h"+str(training))+"    +1 LV",x+22,y+h-60,w-44,46,22,SUN)
	else:
		label(item(key,"desc"),x+22,y+277,w-44,h-290,25,LOW,1,true,true)

func dispatch(_key:String,_arg:Variant=0) -> void: pass

func inventory(y:float,x:float=470) -> void:
	if tutorial<0 and page in ["map","shop","round"]:
		button(t("arsenal19")+("   K" if page!="round" or KEY_K not in prefs.keys.values() else ""),x+411,y-5,237,39,"arsenal19",0,TEAL,true,22)
	for section in 3:
		var list:Array=[s.active,s.reserve,s.uses][section]
		var count:int=[M.capacity(s),3,2][section]
		var left:float=x+[0,810,1150][section]
		label(t(["active","reserve","uses"][section]).to_upper()+"   "+str(list.size())+"/"+str(count),left,y,245,34,21,LOW,0)
		for j in count:
			var px:float=left+j*97
			panel(px,y+42,85,83,INK,TEAL,15)
			if j>=list.size():
				label("+",px,y+42,85,83,34,TEAL)
				continue
			var key:String="u"+str(list[j][0]) if section==2 else "r"+str(list[j])
			var image:=pic(key,px+5,y+46,75,74)
			item_nodes[key]=image
			if key=="r"+str(s.muted): image.modulate=Color(0.4,0.4,0.4)
			var hit:=button("",px,y+42,85,83,"use" if section==2 else "relic",j if section==2 else list[j],Color.TRANSPARENT)
			hit.add_theme_stylebox_override("normal",StyleBoxEmpty.new())
			tip(hit,info(key))
			if section!=2:
				if s.ranks.has(list[j]):
					var badge:=label("III" if s.ranks[list[j]]==3 else "II",px+48,y+96,36,27,18,SUN)
					badge.add_theme_stylebox_override("normal",skin(INK,MINT,8))
				hit.set_meta("rid",list[j])
			else:
				hit.set_meta("use_index",j)

func row_dice(x:float,y:float,w:int,selectable:bool=true) -> void:
	for i in 5:
		var xx:float=x+i*(w+15)
		var d:Dictionary=s.dice[i]
		var n:=button("",xx,y,w,w,"di" if selectable else "inspect",i,MINT if i==di and selectable else TEAL)
		pic("d"+str(D.face(s,i,i)),xx+6,y+5,w-12,w-12)
		label(str(i+1),xx+2,y+2,29,30,18,INK)
		if d.trait_id: pic("m"+str(d.trait_id),xx+w-31,y-5,38,38)
		tip(n,t("die")+" "+str(i+1)+"   /   "+str(d.faces)+"\n"+(info("m"+str(d.trait_id)) if d.trait_id else t("plain")))
