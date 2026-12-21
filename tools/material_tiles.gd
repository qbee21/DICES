extends SceneTree
# Contact sheet of the 25 real die finishes used in shops, journal and forge.
const D=preload("res://scripts/core/data.gd")
const Lens=preload("res://scripts/ui/die_lens.gd")
const TILE=176

func _initialize()->void:
	if "--qa" not in OS.get_cmdline_user_args():quit(1);return
	await process_frame
	var sheet:=Image.create(TILE*5,TILE*5,false,Image.FORMAT_RGBA8)
	for index in 25:
		var model:=Lens.new()
		model.size=Vector2.ONE*352
		model.position=Vector2(-500,-500)
		root.add_child(model)
		var die:=D.die(0)
		die.trait_id=index+1
		model.setup(die,die.faces,2,false,true,0,Color.WHITE,1.22,true)
		await process_frame
		await RenderingServer.frame_post_draw
		var art:=model.view.get_texture().get_image()
		if not art.get_used_rect().has_area():quit(1);return
		art.resize(TILE,TILE,Image.INTERPOLATE_LANCZOS)
		art.convert(Image.FORMAT_RGBA8)
		sheet.blit_rect(art,Rect2i(0,0,TILE,TILE),Vector2i(index%5,floori(index/5.))*TILE)
		model.queue_free()
	sheet.fix_alpha_edges()
	quit(sheet.save_png("res://assets/textures/materials22.png"))
