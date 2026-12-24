extends Control

# Local origin is the centre of the opening. The throw uses these same offsets.
const Art=preload("res://scripts/ui/die_art.gd")
const Preview=preload("res://scripts/core/die_preview.gd")
const OPENING=preload("res://assets/block/cup/opening.svg")
const FRONT=preload("res://assets/block/cup/front.svg")
const FIVE:=[Vector2(-141,2),Vector2(-72,-18),Vector2(0,11),Vector2(72,-16),Vector2(141,1)]
const FOUR:=[Vector2(-121,2),Vector2(-40,-18),Vector2(39,9),Vector2(119,-7)]
const ANGLES:=[-.21,.17,-.10,.28,-.18]
const CELL:=112
var dice:Array[TextureRect]=[]
var lifts:Array[Tween]=[]
var offsets:Array
var on_trunk:=false

func die_offset(i:int)->Vector2:
	return offsets[i]

func set_released(i:int,released:bool)->void:
	dice[i].visible=not released

func _draw()->void:
	if on_trunk:
		draw_set_transform(Vector2(9,164),0.,Vector2(1.,.139))
		draw_circle(Vector2.ZERO,195.,Color("160e13ac"))
		draw_set_transform(Vector2.ZERO)
	draw_texture_rect(OPENING,Rect2(-210,-62,420,204),false)

func _picture(texture:Texture2D,rect:Rect2)->TextureRect:
	var node:=TextureRect.new()
	node.mouse_filter=Control.MOUSE_FILTER_IGNORE
	node.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	node.texture=texture
	node.position=rect.position
	node.size=rect.size
	node.pivot_offset=rect.size*.5
	add_child(node)
	return node

# Render one static strip for all materials. Each die can then move or leave
# separately without another live 3D scene or a readback from the GPU.
func _atlas(count:int,detail:int)->SubViewport:
	var view:=SubViewport.new()
	view.size=Vector2i(CELL*count,CELL)*(2 if detail>0 else 1)
	view.transparent_bg=true
	view.own_world_3d=true
	view.gui_disable_input=true
	view.render_target_update_mode=SubViewport.UPDATE_ONCE
	add_child(view)
	var camera:=Camera3D.new()
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=CELL/62.
	camera.position=Vector3(0,0,4)
	view.add_child(camera)
	camera.current=true
	return view

func _model(view:SubViewport,ui,i:int,side:int,faces:Array)->AtlasTexture:
	var body:=MeshInstance3D.new()
	view.add_child(body)
	Art.decorate(body,ui.s.dice[i],faces,ui.prefs.materials,false,true,ui.prefs.reflections)
	var align:=Basis(Vector3.UP,PI) if side==4 else Basis(Quaternion(Art.NORMALS[side],Vector3.BACK))
	body.basis=Basis(Vector3.RIGHT,.32)*Basis(Vector3.UP,.27 if i%2 else -.34)*align
	body.position.x=(i-(offsets.size()-1)*.5)*CELL/62.
	var cell:=AtlasTexture.new()
	cell.atlas=view.get_texture()
	cell.region=Rect2(i*view.size.y,0,view.size.y,view.size.y)
	return cell

func setup(ui,count:int,interactive:bool)->void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	on_trunk=interactive
	offsets=FOUR if count==4 else FIVE
	var view:=_atlas(count,ui.prefs.materials) if ui.prefs.tray3d else null
	lifts.resize(count)
	for i in count:
		var data:Dictionary=ui.s.dice[i]
		var faces:=Preview.sides(ui.s,i)
		var side:=i
		for f in 6:
			if data.etch[f]:
				side=f
				break
		var span:=Vector2.ONE*(CELL if view else 74)
		var tex:Texture2D=_model(view,ui,i,side,faces) if view else ui.icon_texture("d"+str(faces[side]))
		var die:=_picture(tex,Rect2(die_offset(i)-span*.5,span))
		die.rotation=ANGLES[i]
		die.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
		if not view:Art.polish(die,data.trait_id,data.etch[side],ui.prefs.materials,false,ui.prefs.reflections,faces[side])
		dice.append(die)
		if interactive:_inspect(ui,i,data)
	_picture(FRONT,Rect2(-210,-62,420,253))

func _inspect(ui,i:int,data:Dictionary)->void:
	# Keep targets stationary while the faces rise. Canvas tooltips use layer coordinates.
	var center:=get_transform()*die_offset(i)
	var box:=Vector2(70,80)*scale
	var hit:Button=ui.button("",center.x-box.x*.5,center.y-box.y*.5,box.x,box.y,"inspect",i,Color.TRANSPARENT)
	hit.set_meta("cup_die",i)
	var text:String=ui.t("die")+" "+str(i+1)+"   /   "+str(data.faces)+"\n"+(ui.info("m"+str(data.trait_id)) if data.trait_id else ui.t("plain"))
	ui.tip(hit,text)
	hit.focus_entered.connect(ui.show_tip.bind(hit,text))
	hit.focus_exited.connect(ui.hide_tip)
	var update:=_lift.bind(i,hit,ui.prefs.reduced or ui.prefs.speed==2)
	hit.mouse_entered.connect(update)
	hit.mouse_exited.connect(update)
	hit.focus_entered.connect(update)
	hit.focus_exited.connect(update)

func _lift(i:int,hit:Button,reduced:bool)->void:
	var active:=hit.is_hovered() or hit.has_focus()
	var die:=dice[i]
	var target:=die_offset(i)-die.pivot_offset
	if active:target.y-=14.
	if lifts[i]:lifts[i].kill()
	if reduced:
		die.position=target
		return
	lifts[i]=die.create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	lifts[i].tween_property(die,"position",target,.11)
