extends SceneTree
# Bake the existing combat models once, including paired encounters. No run state.
const Pawn=preload("res://scripts/ui/figurine.gd")
const Sheet=preload("res://scripts/ui/route_sheet.gd")

func _initialize()->void:
	if "--qa" not in OS.get_cmdline_user_args():quit(1);return
	await process_frame
	var view:=SubViewport.new()
	view.size=Vector2i(512,512)
	view.own_world_3d=true
	view.transparent_bg=true
	view.msaa_3d=Viewport.MSAA_4X
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var camera:=Camera3D.new()
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=6.8
	camera.position=Vector3(0,.35,12)
	camera.environment=Environment.new()
	camera.environment.background_mode=Environment.BG_CLEAR_COLOR
	camera.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	camera.environment.ambient_light_color=Color("dfd6ed")
	camera.environment.ambient_light_energy=.55
	view.add_child(camera)
	camera.current=true
	for i in 2:
		var lamp:=DirectionalLight3D.new()
		lamp.rotation_degrees=Vector3(-42,-31,0) if not i else Vector3(-12,134,0)
		lamp.light_color=Color("ffecca" if not i else "9cdfff")
		lamp.light_energy=.94 if not i else .82
		view.add_child(lamp)
	var sheet:=Image.create(Sheet.COLS*Sheet.SIDE,ceili(float(Sheet.IDS.size())/Sheet.COLS)*Sheet.SIDE,false,Image.FORMAT_RGBA8)
	for index in Sheet.IDS.size():
		var id:String=Sheet.IDS[index]
		var ids:Array={"pack":["fight","guard"],"medics":["medic","guard"],"sappers":["fuse","guard"],"necro21":["necro21","guard"]}.get(id,[id])
		var group:=Node3D.new()
		view.add_child(group)
		camera.size=9. if ids.size()>1 else 6.8
		for i in ids.size():
			var pawn:=Pawn.new()
			group.add_child(pawn)
			pawn.neutral=Transform3D(Basis.from_euler(Vector3(-.14,-.24 if i==0 else .21,0)),Vector3.ZERO if ids.size()==1 else Vector3(-1.48+3*i,.28*i,-i))
			pawn.build(ids[i])
			pawn.animate(.33,false)
		await process_frame
		await RenderingServer.frame_post_draw
		var frame:=view.get_texture().get_image()
		var crop:=frame.get_used_rect()
		if not crop.has_area() or crop.size.x>=512 or crop.size.y>=512:
			push_error("Check camera for "+id)
			quit(1)
			return
		var art:=frame.get_region(crop)
		var scale:=float(Sheet.SIDE-6)/maxi(art.get_width(),art.get_height())
		art.resize(roundi(art.get_width()*scale),roundi(art.get_height()*scale),Image.INTERPOLATE_LANCZOS)
		art.convert(Image.FORMAT_RGBA8)
		var pos:=Sheet.cell(index)*Sheet.SIDE+Vector2i((Sheet.SIDE-art.get_width())>>1,Sheet.SIDE-3-art.get_height())
		sheet.blit_rect(art,Rect2i(Vector2i.ZERO,art.get_size()),pos)
		group.queue_free()
	sheet.fix_alpha_edges()
	quit(sheet.save_png("res://assets/textures/route22.png"))
