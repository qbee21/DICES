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
const CHALK=preload("res://assets/block/chalk/Caveat-Bold.ttf")
const STROKE=preload("res://assets/block/chalk/stroke.svg")
const Block=preload("res://scripts/ui/block.gd")
var talk=preload("res://scripts/ui/reactions_block.gd").new()
const INK=Color("19191d")
const SUN=Color("f8b62d")
const CREAM=Color("f5e9ce")
const MINT=Color("77dba9")
const LOW=Color("d0ceca")
const RED=Color("ff856b")
const BLUE=Color("79c7ff")
const PANEL=Color("303137")
const TEAL=Color("605f60")
const RIM=Color("a39a89")
const SAPPHIRE=Color("245d87")
const TIER=[LOW,MINT,BLUE,Color("d3a6ff"),SUN]
const DIM=Color("19191df7")
const HANDS=[[1],[5],[2,2],[2,2,4,4],[3,3,3],[1,2,3,4,5],[2,2,3,3,3],[4,4,4,4],[6,6,6,6,6]]
var words: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://localization/text.json"))
var profile: Dictionary={"version":int(D.balance.version),"unlocked":0,"history":[],"found":[],"wins":0,"runs":0,"best":0.0}
var prefs: Dictionary={"reactions":true,"materials":2,"reflections":true,"tray3d":true,"lang":0,"look":0,"master":80,"sound":85,"music":25,"speed":0,"reduced":false,"grain":true,"crt":true,"chroma":false,"shake":true,"particles":true,"flash":true,"mode":0,"size":0,"vsync":true,"fps":120,"scale":1.0,"keys":{"roll":KEY_SPACE,"bank":KEY_ENTER,"hot":KEY_H,"combos":KEY_C,"dice":KEY_I,"map":KEY_M}}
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
	return item(key)+rank+"   /   "+rarity(key)+"\n"+item(key,"desc")+("\n"+item(key,"flavor") if D.items[key].has("flavor") else "")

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
	st.set_corner_radius_all(mini(rad,7) if rad<32 else rad)
	if border.a>0:
		st.border_color=border
		st.set_border_width_all(3)
	if shadow>0:
		st.shadow_color=Color("0a0909fc")
		st.shadow_size=1
		st.shadow_offset=Vector2(3,shadow)
	return st

# Keep the brush on the control itself so hover, focus and page motion stay in sync.
class Brush extends StyleBox:
	var fill:Color
	var mark:Color

	func _init(bg:Color,line:Color)->void:
		fill=bg
		mark=line

	func _draw(canvas:RID,rect:Rect2)->void:
		var w:=rect.size.x
		var h:=rect.size.y
		if fill.a>0:
			if h<=145 and w<=1024:
				STROKE.draw_rect(canvas,rect,false,fill)
			else:
				# Use short passes at the edges of wide sheets to keep corners legible.
				draw_rect_body(canvas,rect)
		if mark.a>0:
			STROKE.draw_rect(canvas,Rect2(rect.position+Vector2(w*.09,h-6),Vector2(w*.82,7)),false,mark)

	func draw_rect_body(canvas:RID,rect:Rect2)->void:
		var edge:=minf(24,rect.size.y*.2)
		var top:=Rect2(rect.position,Vector2(rect.size.x,edge))
		RenderingServer.canvas_item_add_rect(canvas,rect.grow_individual(-5,-edge*.5,-5,-edge*.5),fill)
		STROKE.draw_rect(canvas,top,false,fill)
		top.position.y=rect.end.y-edge
		STROKE.draw_rect(canvas,top,false,fill)

func brush(bg:Color,line:Color=Color.TRANSPARENT)->StyleBox:
	return Brush.new(bg,line)

func chalk_page()->bool:
	return page!="round" and page!="practice20"

func panel(x:float,y:float,w:float,h:float,bg:Color=PANEL,border:Color=Color.TRANSPARENT,rad:int=16,shadow:int=0) -> Panel:
	var n:=Panel.new()
	if chalk_page() and rad>0 and w>=32 and h>=30:
		var base:=Color("17171bec") if bg==PANEL else bg
		var mark:=Color.TRANSPARENT if border in [TEAL,RIM,INK] else border
		n.add_theme_stylebox_override("panel",brush(base,mark))
	else:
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
	var handwritten:=chalk_page() and not body
	var font:=TEXT if body else (CHALK if handwritten else HEAD)
	if handwritten:sz=roundi(sz*1.28)
	n.add_theme_font_override("font",font)
	var actual:=int(sz*prefs.scale) if wrap else fit(font,txt,sz,w-4)
	if handwritten:actual=mini(actual,roundi(h*.79))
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

func chalk_font()->Font:
	return CHALK

func chalk(txt:String,x:float,y:float,w:float,h:float,sz:int,color:Color=CREAM,align:int=1)->Label:
	var n:=label(txt,x,y,w,h,sz,color,align)
	n.add_theme_font_override("font",CHALK)
	var actual:=fit(CHALK,txt,sz,w-4)
	n.add_theme_font_size_override("font_size",mini(actual,roundi(h*.95)))
	n.add_theme_color_override("font_shadow_color",Color("151417dd"))
	n.add_theme_constant_override("shadow_offset_x",1)
	n.add_theme_constant_override("shadow_offset_y",2)
	return n

func paint(x:float,y:float,w:float,h:float,color:Color)->TextureRect:
	var n:=TextureRect.new()
	n.texture=STROKE
	n.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	n.stretch_mode=TextureRect.STRETCH_SCALE
	n.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	n.self_modulate=color
	n.pivot_offset=Vector2(w,h)*.5
	put(n,x,y,w,h)
	return n

func icon_texture(asset:String)->Texture2D:
	if asset=="textures/logo":return load("res://assets/block/logo.png")
	if asset.begins_with("player"):return Block.person(Block.PEOPLE[int(asset.substr(6))])
	if asset in ["pack","medics","sappers"]:return Block.person({"pack":"guard","medics":"medic","sappers":"fuse"}[asset])
	if asset in Block.PEOPLE:return Block.person(asset)
	if D.items.has(asset):return load("res://assets/block/items/"+asset+".svg")
	if asset in ["d1","d2","d3","d4","d5","d6"]:return load("res://assets/icons/"+asset+".svg")
	return load("res://assets/block/icons/"+asset+".svg")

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
	var above:=n.position.y-tooltip.size.y-14
	var below:=n.position.y+n.size.y+14
	var top:=above if (n.has_meta("relic_help") and above>=12) or below+tooltip.size.y>1068 else below
	tooltip.position=Vector2(clampf(n.get_rect().get_center().x-tooltip.size.x*.5,20,1900-tooltip.size.x),clampf(top,12,1068-tooltip.size.y))
	tooltip.show()

func hide_tip() -> void:
	if is_instance_valid(tooltip): tooltip.hide()

func button(txt:String,x:float,y:float,w:float,h:float,key:String,arg:Variant=0,color:Color=TEAL,enabled:bool=true,sz:int=29) -> Button:
	var n:=Button.new()
	n.text=txt
	if chalk_page():
		brush_button(n,w,h,key,color,sz)
	else:
		table_button(n,h,w,key,color,sz)
	n.disabled=not enabled
	put(n,x,y,w,h)
	n.mouse_filter=Control.MOUSE_FILTER_STOP
	n.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND if enabled else Control.CURSOR_ARROW
	n.pressed.connect(dispatch.bind(key,arg))
	if enabled: buttons.append(n)
	return n

func brush_button(n:Button,w:float,h:float,key:String,color:Color,sz:int)->void:
	var plain:=color.a==0
	var accent:=color
	if key in ["start","node","confirm"]:accent=SUN
	var base:=Color("35353dfa")
	if plain:base=Color.TRANSPARENT
	elif accent==SUN or accent==RED:base=accent
	elif accent==MINT or accent==SAPPHIRE:base=Color("225049")
	elif accent==PANEL:base=DIM
	var fg:=INK if base in [SUN,RED] else CREAM
	var line:=MINT if accent in [SAPPHIRE,MINT] else Color.TRANSPARENT
	var hover:=Color("fff2cc28") if plain else base.lightened(.14)
	n.add_theme_stylebox_override("normal",brush(base,line))
	n.add_theme_stylebox_override("hover",brush(hover,fg))
	n.add_theme_stylebox_override("disabled",brush(Color.TRANSPARENT if plain else Color("26252ad9")))
	n.add_theme_stylebox_override("pressed",brush(hover.darkened(.24),fg))
	n.add_theme_stylebox_override("hover_pressed",n.get_theme_stylebox("pressed"))
	n.add_theme_stylebox_override("focus",brush(Color.TRANSPARENT,CREAM))
	n.add_theme_font_override("font",CHALK)
	n.add_theme_font_size_override("font_size",mini(roundi(h*.74),fit(CHALK,n.text,roundi(sz*1.38),w*.86)))
	n.clip_text=true
	for state in ["font_color","font_hover_color","font_pressed_color","font_hover_pressed_color","font_focus_color"]:
		n.add_theme_color_override(state,fg)
	n.add_theme_color_override("font_disabled_color",Color("a6a4a1"))

func table_button(n:Button,h:float,w:float,key:String,color:Color,sz:int)->void:
	var txt:=n.text
	n.add_theme_font_override("font",HEAD)
	n.add_theme_font_size_override("font_size",fit(HEAD,txt,sz,w-34))
	var fill:=PANEL if color==TEAL else color
	if color==MINT and txt:fill=SAPPHIRE
	if key in ["start","node","bank","confirm"] and txt:fill=SUN
	var rim:=INK if fill==SUN else RIM
	if fill.a==0:rim=Color.TRANSPARENT
	elif not txt and color==TEAL:rim=Color("948e85")
	for state in ["normal","hover","pressed","disabled","focus","hover_pressed"]:
		var bg:=fill
		var edge:=rim
		match state:
			"hover":
				bg=fill.lightened(.14)
				edge=CREAM
			"pressed","hover_pressed":bg=fill.darkened(.16)
			"disabled":
				bg=Color("303137")
				edge=Color("636369")
			"focus":
				bg=Color.TRANSPARENT
				edge=Color("fff4bf")
		var style:=skin(bg,edge,mini(16,roundi(h*.2)),4 if state in ["normal","hover"] and fill.a>0 else 0)
		if state=="focus":style.set_expand_margin_all(4)
		elif edge.a>0:style.set_border_width_all(3 if h>=72 else 2)
		n.add_theme_stylebox_override(state,style)
	var fg:=INK if fill.srgb_to_linear().get_luminance()>.28 else CREAM
	for state in ["font_color","font_hover_color","font_pressed_color","font_hover_pressed_color","font_focus_color"]: n.add_theme_color_override(state,fg)
	n.add_theme_color_override("font_disabled_color",Color("aaa9a4"))

func edit(txt:String,x:float,y:float,w:float,h:float) -> LineEdit:
	var box:=LineEdit.new()
	box.add_theme_stylebox_override("normal",brush(INK,LOW))
	box.add_theme_stylebox_override("focus",brush(INK,SUN))
	box.add_theme_color_override("font_color",CREAM)
	box.add_theme_color_override("font_placeholder_color",LOW)
	box.text=txt
	box.alignment=HORIZONTAL_ALIGNMENT_CENTER
	box.add_theme_font_override("font",CHALK)
	box.add_theme_font_size_override("font_size",39)
	box.max_length=64
	put(box,x,y,w,h)
	box.mouse_filter=Control.MOUSE_FILTER_STOP
	return box

func page_title(title:String,x:float,w:float)->void:
	var span:=minf(w,CHALK.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,68).x+104)
	var left:=x+(w-span)*.5
	paint(left,18,span,102,Color("141318ef"))
	chalk(title,left+19,19,span-38,85,62)
	paint(left+span*.17,98,span*.66,8,SUN).rotation=-.025

func header(title:String,back:bool=true,money:bool=false,title_width:int=1110) -> void:
	pic("textures/logo",52,20,280,106)
	if back and money:title_width=mini(966,title_width)
	page_title(title,350,title_width)
	if back: button("‹   "+t("back"),1610,41,240,64,"back")
	if money: chips(1575 if not back else 1340,43)

func chips(x:float,y:float) -> void:
	paint(x,y-5,204,74,INK)
	pic("chip",x+19,y+1,60,60)
	label(str(s.chips),x+68,y,125,62,35,SUN)

func relic_help(key:String,x:float,y:float)->void:
	var info_icon:=label("i",x,y,48,48,30,CREAM)
	info_icon.add_theme_color_override("font_color",TIER[int(D.items[key].tier)])
	info_icon.add_theme_stylebox_override("normal",brush(Color("3c3b42")))
	info_icon.set_meta("relic_help",key)
	info_icon.mouse_default_cursor_shape=Control.CURSOR_HELP
	tip(info_icon,card_help(key))

func card_help(key:String)->String:
	var details:="example" if D.items[key].has("example") else "desc"
	return item(key)+"\n"+item(key,details)+"\n"+item(key,"flavor")

func item_card(key:String,x:float,y:float,w:float,h:float,training:int=-1,banner:String="") -> void:
	var special:bool=key in D.items
	var tier:=int(D.items[key].tier) if special else 0
	var col:Color=SUN
	if special:col=RED if D.items[key].get("cursed",false) else (MINT if banner else TIER[tier])
	panel(x,y,w,h,Color("17171bf7"))
	var side:=142
	pic(key,x+(w-side)*.5,y+90-side*.5,side,side)
	if special:relic_help(key,x+w-64,y+15)
	if special:label(banner if banner else rarity(key),x+14,y+153,w-28,38,23,col)
	var title:=item(key) if special else t(key)
	var desc:=item(key,"desc") if special else t(key+"info")
	label(title,x+16,y+190,w-32,53,33)
	paint(x+w*.23,y+242,w*.54,6,col).rotation=-.018
	var extra:=48 if training>=0 else 0
	label(desc,x+23,y+252,w-46,h-265-extra,25,CREAM,1,true,true)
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
				label("+",px,y+42,side,side,30,Color("928b7f"))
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
