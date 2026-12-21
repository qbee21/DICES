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
const INK=Color("120d26")
const SUN=Color("ffc13d")
const CREAM=Color("fff2d6")
const MINT=Color("80e4b7")
const LOW=Color("d4c8eb")
const RED=Color("ff856b")
const BLUE=Color("7fc7ff")
const PANEL=Color("25183f")
const TEAL=Color("574376")
const RIM=Color("d39b56")
const SAPPHIRE=Color("204bb9")
const TIER=[LOW,MINT,BLUE,Color("d3a6ff"),SUN]
const DIM=Color("18122df7")
const KIT_ART=["set0","set1","set2","set3","set4","set5","set6","set7","set8","set9","chip","level"]
const PLACE_ART=["shop","workshop","training","cache","altar","casino","vault","treasury","pawn","scrap","arcade","rare"]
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
		st.shadow_color=Color("08041dba")
		st.shadow_size=3
		st.shadow_offset=Vector2(0,shadow)
	return st

func panel(x:float,y:float,w:float,h:float,bg:Color=PANEL,border:Color=Color.TRANSPARENT,rad:int=16,shadow:int=0) -> Panel:
	var n:=Panel.new()
	var trim:=RIM if border==TEAL and w>=300 and h>=90 else border
	var frame:=skin(bg,trim,rad,shadow)
	if trim==RIM:frame.set_border_width_all(2)
	n.add_theme_stylebox_override("panel",frame)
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

func sheet_icon(sheet:Texture2D,cell:Vector2i,side:int)->AtlasTexture:
	var region:=AtlasTexture.new()
	region.atlas=sheet
	region.region=Rect2(cell*side,Vector2i.ONE*side)
	region.filter_clip=true
	return region

func icon_texture(asset:String)->Texture2D:
	if asset in KIT_ART:
		var kit:=KIT_ART.find(asset)
		return sheet_icon(preload("res://assets/textures/kits22.png"),Vector2i(kit%4,floori(kit/4.)),362)
	if asset in PLACE_ART or asset in ["forge","grandforge"]:
		var place:=1 if asset in ["forge","grandforge"] else PLACE_ART.find(asset)
		return sheet_icon(preload("res://assets/textures/places22.png"),Vector2i(place%4,floori(place/4.)),362)
	if asset.begins_with("r") and asset.substr(1).is_valid_int():
		var relic:=int(asset.substr(1))-63
		if relic in range(6):
			return sheet_icon(preload("res://assets/textures/relics22.png"),Vector2i(relic%3,floori(relic/3.)),512)
	if asset.begins_with("m") and asset.substr(1).is_valid_int():
		var material_id:=int(asset.substr(1))-1
		if material_id in range(25):
			return sheet_icon(preload("res://assets/textures/materials22.png"),Vector2i(material_id%5,floori(material_id/5.)),176)
	return load("res://assets/"+(asset if "/" in asset else "icons/"+asset)+".svg")

func pic(asset:String,x:float,y:float,w:float,h:float) -> TextureRect:
	var n:=TextureRect.new()
	if not cached.has(asset):cached[asset]=icon_texture(asset)
	n.texture=cached[asset]
	if n.texture is AtlasTexture:n.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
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
	var fill:=PANEL if color==TEAL else color
	if color==MINT and txt:fill=SAPPHIRE
	if key in ["start","node","bank","confirm"] and txt:fill=SUN
	var rim:=Color("ffe189") if fill==SUN else RIM
	if fill.a==0:rim=Color.TRANSPARENT
	elif not txt and color==TEAL:rim=Color("77629e")
	for state in ["normal","hover","pressed","disabled","focus","hover_pressed"]:
		var bg:=fill
		var edge:=rim
		match state:
			"hover":
				bg=fill.lightened(.14)
				edge=CREAM
			"pressed","hover_pressed":bg=fill.darkened(.16)
			"disabled":
				bg=Color("241d39")
				edge=Color("58496d")
			"focus":
				bg=Color.TRANSPARENT
				edge=Color("fff4bf")
		var style:=skin(bg,edge,mini(16,roundi(h*.2)),4 if state in ["normal","hover"] and fill.a>0 else 0)
		if state=="focus":style.set_expand_margin_all(4)
		elif edge.a>0:style.set_border_width_all(3 if h>=72 else 2)
		n.add_theme_stylebox_override(state,style)
	var fg:=INK if fill.get_luminance()>0.32 else CREAM
	for state in ["font_color","font_hover_color","font_pressed_color","font_hover_pressed_color","font_focus_color"]: n.add_theme_color_override(state,fg)
	n.add_theme_color_override("font_disabled_color",Color("a79bbf"))
	n.disabled=not enabled
	put(n,x,y,w,h)
	n.mouse_filter=Control.MOUSE_FILTER_STOP
	n.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND if enabled else Control.CURSOR_ARROW
	n.pressed.connect(dispatch.bind(key,arg))
	if enabled: buttons.append(n)
	return n

func edit(txt:String,x:float,y:float,w:float,h:float) -> LineEdit:
	var box:=LineEdit.new()
	box.add_theme_stylebox_override("normal",skin(INK,TEAL,12))
	box.add_theme_stylebox_override("focus",skin(INK,SUN,12))
	box.add_theme_color_override("font_color",CREAM)
	box.add_theme_color_override("font_placeholder_color",LOW)
	box.text=txt
	box.alignment=HORIZONTAL_ALIGNMENT_CENTER
	box.add_theme_font_override("font",HEAD)
	box.add_theme_font_size_override("font_size",32)
	box.max_length=64
	put(box,x,y,w,h)
	box.mouse_filter=Control.MOUSE_FILTER_STOP
	return box

func header(title:String,back:bool=true,money:bool=false,title_width:int=1110) -> void:
	pic("textures/logo",52,20,280,106)
	if back and money:title_width=mini(966,title_width)
	var span:=minf(title_width,HEAD.get_string_size(title.to_upper(),HORIZONTAL_ALIGNMENT_LEFT,-1,50).x+118)
	var x:=350.+(title_width-span)*.5
	panel(x,29,span,89,DIM,RIM,20,5)
	var pad:=16 if span<390 else 47
	if pad>16:
		for side in [x+7,x+span-49]:label("✦",side,31,42,83,27,SUN)
	label(title.to_upper(),x+pad,30,span-2*pad,84,48)
	if back: button("‹   "+t("back"),1610,41,240,64,"back")
	if money: chips(1575 if not back else 1340,43)

func chips(x:float,y:float) -> void:
	panel(x,y,204,62,INK,RIM)
	var stack:=preload("res://scripts/ui/gilt22.gd").new()
	stack.kind="chips"
	stack.position=Vector2(x+46,y+30)
	stack.scale=Vector2(.58,.58)
	stack.seed_id=5
	layer.add_child(stack)
	label(str(s.chips),x+68,y,125,62,35,SUN)

func relic_help(key:String,x:float,y:float)->void:
	var info_icon:=label("i",x,y,48,48,30,CREAM)
	info_icon.add_theme_stylebox_override("normal",skin(INK,TIER[int(D.items[key].tier)],24))
	info_icon.set_meta("relic_help",key)
	info_icon.mouse_default_cursor_shape=Control.CURSOR_HELP
	tip(info_icon,item(key)+"\n"+item(key,"example"))

func item_card(key:String,x:float,y:float,w:float,h:float,training:int=-1,banner:String="") -> void:
	var special:bool=key in D.items
	var tier:=int(D.items[key].tier) if special else 0
	var col:Color=SUN
	if special:col=RED if D.items[key].get("cursed",false) else (MINT if banner else TIER[tier])
	panel(x,y,w,h,Color("1c1134f6"),RIM,21,6)
	panel(x+6,y+6,w-12,h-12,Color.TRANSPARENT,Color(col,.48),16)
	var art:=preload("res://scripts/ui/gilt22.gd").new()
	art.kind="relic"
	art.extent=Vector2(w,158)
	art.position=Vector2(x,y+12)
	art.trim=col
	layer.add_child(art)
	var side:=158 if key in ["r63","r64","r65","r66","r67","r68"] else 136
	pic(key,x+(w-side)*.5,y+90-side*.5,side,side)
	if special and D.items[key].has("example"):relic_help(key,x+w-64,y+15)
	if special:label((banner if banner else rarity(key)).to_upper(),x+14,y+163,w-28,32,21,col)
	var title:=item(key) if special else t(key)
	var desc:=item(key,"desc") if special else t(key+"info")
	panel(x+13,y+199,w-26,53,Color("302047"),Color(col,.6),13)
	label(title,x+26,y+199,w-52,53,31)
	var extra:=48 if training>=0 else 0
	label(desc,x+23,y+256,w-46,h-272-extra,25,CREAM,1,true,true)
	if training>=0:
		panel(x+20,y+h-56,w-40,41,INK)
		label(t("h"+str(training))+"    +1 LV",x+22,y+h-56,w-44,41,22,SUN)

func dispatch(_key:String,_arg:Variant=0) -> void: pass

func inventory(y:float,x:float=470) -> void:
	var store:=page=="shop"
	if tutorial<0 and page in ["map","shop","round"]:
		button(t("arsenal19")+("   K" if page!="round" or KEY_K not in prefs.keys.values() else ""),x+(325 if store else 411),y-5,237,39,"arsenal19",0,TEAL,true,22)
	for section in 3:
		var list:Array=[s.active,s.reserve,s.uses][section]
		var count:int=[M.capacity(s),3,2][section]
		var left:float=[x,1290,1610][section] if store else x+[0,810,1150][section]
		var side:=63 if store and section==0 else (73 if store else 85)
		label(t(["active","reserve","uses"][section]).to_upper()+"   "+str(list.size())+"/"+str(count),left,y,245,34,21,LOW,0)
		for j in count:
			var px:float=left+j*(side+(8 if store else 12))
			panel(px,y+42,side,side,INK,TEAL,13)
			if j>=list.size():
				label("+",px,y+42,side,side,30,Color("947bab"))
				continue
			var key:String="u"+str(list[j][0]) if section==2 else "r"+str(list[j])
			var image:=pic(key,px+5,y+47,side-10,side-10)
			item_nodes[key]=image
			if key=="r"+str(s.muted): image.modulate=Color(0.4,0.4,0.4)
			var hit:=button("",px,y+42,side,side,"use" if section==2 else "relic",j if section==2 else list[j],Color.TRANSPARENT)
			hit.add_theme_stylebox_override("normal",StyleBoxEmpty.new())
			tip(hit,info(key))
			if section!=2:
				if s.ranks.has(list[j]):
					var badge:=label("III" if s.ranks[list[j]]==3 else "II",px+side-37,y+side+11,36,27,18,SUN)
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
