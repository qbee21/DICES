extends RefCounted

# A physical side has its own identity, even when two faces share a value.
# +Y, +Z, +X, -X, -Z, -Y match the tray and the inspection camera.
const SKIN=preload("res://assets/shaders/die_skin.gdshader")
const NORMALS:=[Vector3.UP,Vector3.BACK,Vector3.RIGHT,Vector3.LEFT,Vector3.FORWARD,Vector3.DOWN]
const TANGENTS:=[Vector3.RIGHT,Vector3.RIGHT,Vector3.BACK,Vector3.FORWARD,Vector3.LEFT,Vector3.RIGHT]
# Pigment, secondary color, inlay, shoulder radius, edge contour.
# Contours 0 round, 1 faceted, 2 stepped metal, 3 crystal, 4 carved.
const FINISH:=[
	["ffeabd","b17547","ffffec",.143,0], # plain
	["f6a39c","923661","fff6d8",.14,0], # polished
	["345268","102235","ffd080",.109,4], # engraved
	["d9a051","7a3a20","ffeb98",.101,2], # brass
	["53657d","242136","b4bdce",.103,1], # lead
	["ffebc5","985839","f9d690",.154,4], # bone
	["ee8452","753332","6dddbb",.116,2], # copper
	["ff992e","9f2819","ffed84",.145,3], # amber
	["83a8c9","273450","eff9fc",.096,2], # steel
	["d8e6e9","525693","eaffff",.113,4], # silver
	["183b64","0e1130","50ffaf",.144,0], # resonant
	["16418b","100b36","77faff",.124,2], # charged
	["f8e1ff","70bcd9","ffa4bc",.16,0], # pearl
	["43c99b","0c4e46","fadd83",.118,4], # jade
	["52362f","130f1f","ffbf57",.102,2], # mechanical
	["a081fa","472084","ffc4fa",.157,3], # crystalline
	["ffba28","b4550d","ffffa9",.105,4], # gold
	["e9424a","114d98","f6f9ff",.116,2], # magnet
	["a83390","270752","ff93da",.148,0], # plasma
	["8d9fdf","242563","fff2af",.143,4], # echo
	["293829","121727","b9ff39",.114,2], # radioactive
	["242445","090728","ef947c",.133,0], # gravity
	["a9edff","2399bb","ffffff",.169,3], # diamond
	["391d2e","120f20","ff6615",.124,1], # fire
	["47277c","100c35","69effb",.152,0], # cosmos
	["151127","070410","ff875b",.163,0] # singularity
]
const MOVING:=[1,7,9,10,11,12,14,15,16,18,19,20,21,22,23,24,25]
static var meshes:Dictionary={}

static func live(die:Dictionary,quality:int,animated:bool)->bool:
	return animated and quality>0 and (die.trait_id in MOVING or die.etch.count(0)<6)

# Cache the rounded boxes. A narrow recessed ledge around each panel catches light
# on raised trim. A crystal uses a wide flat cut rather than a rounded shoulder.
static func shell(id:int,quality:int)->ArrayMesh:
	var key:=id*3+quality
	if meshes.has(key):return meshes[key]
	var finish:Array=FINISH[id]
	var shape:int=finish[4]
	var radius:float=finish[3]
	var core:=.5-radius
	var outer:=[core]
	if shape in [2,4] and quality>0:
		outer=[core-.043,core-.032,core-.021,core]
	var sections:=2+quality
	if shape in [1,3]:sections=2
	for j in range(1,sections+1):outer.append(core+radius*j/sections)
	var grid:Array=[]
	for i in range(outer.size()-1,-1,-1):grid.append(-outer[i])
	grid.append_array(outer)
	var stride:=grid.size()
	var vertices:=PackedVector3Array()
	var normals:=PackedVector3Array()
	var uvs:=PackedVector2Array()
	var attrs:=PackedVector2Array()
	var indices:=PackedInt32Array()
	for f in 6:
		var axis:Vector3=NORMALS[f]
		var u:Vector3=TANGENTS[f]
		var v:=u.cross(axis)
		for y in stride:
			for x in stride:
				var pos:Vector3=axis*.5+u*grid[x]+v*grid[y]
				var inside:=pos.clamp(Vector3.ONE*(-core),Vector3.ONE*core)
				var norm:=(pos-inside).normalized()
				var world:=inside+norm*radius
				if shape in [1,3]:
					world=inside+norm*radius*lerpf(1.,1./norm.abs().dot(Vector3.ONE),.51 if shape==1 else .66)
				var p:=Vector2(u.dot(world),v.dot(world))
				var edge:=maxf(absf(p.x),absf(p.y))
				if shape in [2,4] and quality>0 and absf(edge-core+.032)<.001:
					world-=axis*.009
				var idx:=vertices.size()
				vertices.append(world)
				normals.append(norm)
				uvs.append(p)
				attrs.append(Vector2(f,edge))
				if y and x:
					indices.append_array(PackedInt32Array([idx-stride-1,idx-stride,idx,idx-stride-1,idx,idx-1]))
	var arrays:=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=vertices
	arrays[Mesh.ARRAY_NORMAL]=normals
	arrays[Mesh.ARRAY_TEX_UV]=uvs
	arrays[Mesh.ARRAY_TEX_UV2]=attrs
	arrays[Mesh.ARRAY_INDEX]=indices
	var mesh:=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	meshes[key]=mesh
	return mesh

static func decorate(body:MeshInstance3D,die:Dictionary,values:Array,quality:int,animated:bool,active:bool,reflections:bool=true)->void:
	var id:=clampi(die.trait_id,0,FINISH.size()-1)
	var fused:=clampi(die.fused,0,FINISH.size()-1)
	var detail:=clampi(quality,0,2)
	var skin:Array=FINISH[id]
	var etch:Array=die.etch
	var shell_mesh:=shell(id,detail)
	if body.mesh!=shell_mesh:body.mesh=shell_mesh
	var mat:=body.material_override as ShaderMaterial
	if not mat or mat.shader!=SKIN:
		mat=ShaderMaterial.new()
		mat.shader=SKIN
		body.material_override=mat
	mat.set_shader_parameter("reflections",reflections and detail>0)
	mat.set_shader_parameter("style",id)
	mat.set_shader_parameter("contour",skin[4])
	mat.set_shader_parameter("rim",.5-float(skin[3]))
	mat.set_shader_parameter("base_tone",Color(skin[0]))
	mat.set_shader_parameter("shade_tone",Color(skin[1]))
	mat.set_shader_parameter("inlay",Color(skin[2]))
	mat.set_shader_parameter("fused_tone",Color(FINISH[fused][0]))
	mat.set_shader_parameter("fused",bool(fused))
	mat.set_shader_parameter("detail",detail)
	mat.set_shader_parameter("motion",live(die,detail,animated))
	mat.set_shader_parameter("ink_strength",1. if active else .49)
	mat.set_shader_parameter("faces_a",Vector3(values[0],values[1],values[2]))
	mat.set_shader_parameter("faces_b",Vector3(values[3],values[4],values[5]))
	mat.set_shader_parameter("etch_a",Vector3(etch[0],etch[1],etch[2]))
	mat.set_shader_parameter("etch_b",Vector3(etch[3],etch[4],etch[5]))
