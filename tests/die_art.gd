extends SceneTree

const Art=preload("res://scripts/ui/die_art.gd")
const ComboFX=preload("res://scripts/ui/combo_fx.gd")
const D=preload("res://scripts/core/data.gd")
var checks:=0
var bad:=0

func verify(ok:bool,msg:String)->void:
	checks+=1
	if not ok:
		bad+=1
		print("FAIL ",msg)

func _initialize()->void:
	if "--qa" not in OS.get_cmdline_user_args():quit(1);return
	var dice:=PackedVector2Array([Vector2.ZERO,Vector2(250,0),Vector2(500,0)])
	var links:=ComboFX.links(dice[0],dice[2],dice)
	verify(links.size()==4 and links[1].x<175. and links[2].x>325.,"pair skips the unrelated die")
	verify(ComboFX.links(dice[0],Vector2(50,0),dice).is_empty(),"stroke starts outside the face")
	var stage:=Node3D.new()
	root.add_child(stage)
	var camera:=Camera3D.new()
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=7.6
	camera.position=Vector3(0,0,9)
	camera.current=true
	stage.add_child(camera)
	var flat:=Control.new()
	root.add_child(flat)
	flat.hide()
	var cell:=Vector2(1920,1080)/Vector2(9,4)
	for i in 36:
		var body:=MeshInstance3D.new()
		stage.add_child(body)
		var tile:=TextureRect.new()
		tile.texture=preload("res://assets/icons/d1.svg")
		tile.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		tile.size=Vector2.ONE*cell.x*.82
		tile.position=cell*Vector2(.5+i%9,.5+floori(i/9.))-tile.size*.5
		flat.add_child(tile)
		body.transform=Transform3D(Basis.from_euler(Vector3(.29,-.33,.1)),Vector3((i%9-4)*1.46,(1.5-floori(i/9.))*1.78,0))
		var die:Dictionary=D.die(i)
		die.trait_id=mini(25,i)
		if i>=26:
			die.trait_id=8
			die.etch[1]=i-24
		if i==0:
			die.faces=[1,1,1,1,5,6]
			die.etch=[0,1,2,3,0,0]
		var vals:Array=die.faces.duplicate()
		vals[1]=1+i%6
		var before:=die.duplicate(true)
		for quality in 3:
			Art.decorate(body,die,vals,quality,false,true)
			Art.polish(tile,die.trait_id,die.etch[1],quality,false,true,vals[1])
			var mat:ShaderMaterial=body.material_override
			var print_ink:=tile.material as ShaderMaterial
			verify(print_ink.get_shader_parameter("value")==vals[1],"flat pips")
			verify(print_ink.get_shader_parameter("mark")==die.etch[1],"flat sticker")
			verify(print_ink.get_shader_parameter("base_tone")==mat.get_shader_parameter("base_tone"),"shared palette")
			verify(not print_ink.get_shader_parameter("motion"),"flat reduced motion")
			if i==0:
				verify(mat.get_shader_parameter("faces_a")==Vector3.ONE and mat.get_shader_parameter("faces_b")==Vector3(1,5,6),"duplicate values")
				verify(mat.get_shader_parameter("etch_a")==Vector3(0,1,2) and mat.get_shader_parameter("etch_b").x==3,"stickers do not collapse")
			verify(mat.get_shader_parameter("faces_a").y==vals[1],"present side")
			verify(mat.get_shader_parameter("etch_a").y==die.etch[1],"physical etching")
			verify(not mat.get_shader_parameter("motion"),"static mode")
			verify(mat.get_shader_parameter("reflections")==(quality>0),"reflections")
			verify(body.mesh.get_aabb().size.is_equal_approx(Vector3.ONE),"unit size")
			verify(die==before,"no mutation")
	if DisplayServer.get_name()!="headless":
		await process_frame
		await RenderingServer.frame_post_draw
		var img:=root.get_texture().get_image()
		img.save_png("res://.tools/dice_gallery18.png")
		stage.hide()
		flat.show()
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://.tools/dice_flat_block.png")
	print("DieArt ",checks," checks, ",bad," failures")
	flat.queue_free()
	stage.queue_free()
	await process_frame
	quit(int(bad>0))
