extends RefCounted

# A physical side has its own identity, even when two faces share a value.
# +Y, +Z, +X, -X, -Z, -Y match the tray and the inspection camera.
const SKIN=preload("res://assets/shaders/die_skin.gdshader")
const NORMALS:=[Vector3.UP,Vector3.BACK,Vector3.RIGHT,Vector3.LEFT,Vector3.FORWARD,Vector3.DOWN]
const TANGENTS:=[Vector3.RIGHT,Vector3.RIGHT,Vector3.BACK,Vector3.FORWARD,Vector3.LEFT,Vector3.RIGHT]
const FLAT=preload("res://assets/shaders/die.gdshader")
# Ink on the shell, shadow, accent, shoulder radius and bevel. Index matches m1..25.
const FINISH:=[
	["fff3d8","c7a572","ffffff",.143,0],
	["e0363d","8a111e","ff9377",.14,0],
	["459bd8","19202c","f8b62d",.109,4],
	["db9a43","77442d","ffe487",.101,2],
	["25252b","101013","737380",.103,1],
	["eed39b","a97644","fff1c7",.154,4],
	["db7843","6b2819","ffbf87",.116,2],
	["f46b24","492723","fda33d",.145,3],
	["879aaa","34414e","dfeaf4",.096,2],
	["c6e5f1","303137","ffffff",.113,4],
	["383b43","18181c","e05332",.144,0],
	["242426","101113","f8b62d",.124,2],
	["f6e8ca","459bd8","e54a44",.16,0],
	["6dbc89","2b6847","d3f2a4",.118,4],
	["37383b","141519","868786",.102,2],
	["7765ac","251e36","f5bf37",.157,3],
	["ffbc31","a95415","fff59b",.105,4],
	["e34a49","2161a5","fff8db",.116,2],
	["fff2d6","d7423b","42a6c8",.148,0],
	["5a409c","2e235a","e584df",.143,4],
	["bcf23c","529045","fff9a4",.114,2],
	["d48a4a","8e452b","f9bb71",.133,0],
	["6cc9fb","18639a","deffff",.169,3],
	["d93920","711e24","ffc530",.124,1],
	["4e98d5","283342","f9a332",.152,0],
	["231e29","0e0e0f","fbc744",.163,0]
]
const MOVING:=[1,3,4,6,8,9,10,11,16,18,19,20,22,23,25]
static var meshes:Dictionary={}

static func live(die:Dictionary,quality:int,animated:bool)->bool:
	return animated and quality>0 and (die.trait_id in MOVING or die.etch.count(0)<6)

# Cache the rounded boxes. A narrow recessed ledge around each panel catches light
# on raised trim. Shapes 1 and 3 use a broad, flat cut on the shoulder.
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

static func polish(die:TextureRect,style:int,mark:int,quality:int,animated:bool,reflections:bool,value:int)->void:
	var mat:=ShaderMaterial.new()
	mat.shader=FLAT
	var id:=clampi(style,0,FINISH.size()-1)
	palette(mat,id,clampi(quality,0,2),animated and (id in MOVING or mark!=0),reflections)
	mat.set_shader_parameter("mark",mark)
	mat.set_shader_parameter("value",value)
	die.material=mat

static func palette(mat:ShaderMaterial,id:int,detail:int,animated:bool,reflections:bool)->void:
	var skin:Array=FINISH[id]
	mat.set_shader_parameter("reflections",reflections and detail>0)
	mat.set_shader_parameter("style",id)
	mat.set_shader_parameter("base_tone",Color(skin[0]))
	mat.set_shader_parameter("shade_tone",Color(skin[1]))
	mat.set_shader_parameter("inlay",Color(skin[2]))
	mat.set_shader_parameter("detail",detail)
	mat.set_shader_parameter("motion",animated and detail>0)

static func decorate(body:MeshInstance3D,die:Dictionary,values:Array,quality:int,animated:bool,active:bool,reflections:bool=true)->void:
	var id:=clampi(die.trait_id,0,FINISH.size()-1)
	var fused:=clampi(die.fused,0,FINISH.size()-1)
	var detail:=clampi(quality,0,2)
	var etch:Array=die.etch
	var shell_mesh:=shell(id,detail)
	if body.mesh!=shell_mesh:body.mesh=shell_mesh
	var mat:=body.material_override as ShaderMaterial
	if not mat or mat.shader!=SKIN:
		mat=ShaderMaterial.new()
		mat.shader=SKIN
		body.material_override=mat
	palette(mat,id,detail,live(die,detail,animated),reflections)
	mat.set_shader_parameter("fused_tone",Color(FINISH[fused][0]))
	mat.set_shader_parameter("fused",bool(fused))
	mat.set_shader_parameter("ink_strength",1. if active else .49)
	mat.set_shader_parameter("faces_a",Vector3(values[0],values[1],values[2]))
	mat.set_shader_parameter("faces_b",Vector3(values[3],values[4],values[5]))
	mat.set_shader_parameter("etch_a",Vector3(etch[0],etch[1],etch[2]))
	mat.set_shader_parameter("etch_b",Vector3(etch[3],etch[4],etch[5]))
