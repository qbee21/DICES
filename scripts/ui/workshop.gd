extends Node3D
# Reusable unit meshes. Static elements are grouped in one draw per finish and shape.
const SURFACE=preload("res://assets/shaders/cabinet.gdshader")
const GLOW=preload("res://assets/shaders/halo.gdshader")
const OAK="884425"
const BEAM="4c2620"
const BRASS="f0ae44"
const LIGHT="ffdf87"
const DARK="16212a"
const COPPER="ac6233"
const GREEN="226860"
const BONE="ffe6b7"
const RED="d94632"
const BLUE="4daeca"
const GEM="43f1cd"
const INK="140f1b"
const FLAT=0
const WOOD=1
const METAL=2
const FELT=3
const ROUND=4
const LIT=5
const WALL=6
const GLASS=7

var surfaces:Dictionary={}
var primitives:Dictionary={}
var batch:Dictionary={}
var batching:=false

func mat(col:String,finish:int)->ShaderMaterial:
	var tag:=col+str(finish)
	if not surfaces.has(tag):
		var m:=ShaderMaterial.new()
		m.shader=SURFACE
		m.set_shader_parameter("paint",Color(col))
		m.set_shader_parameter("finish",finish)
		surfaces[tag]=m
	return surfaces[tag]

func primitive(shape:String)->Mesh:
	if not primitives.has(shape):
		var mesh:Mesh
		match shape:
			"orb":
				var sphere:=SphereMesh.new()
				sphere.radial_segments=16
				sphere.rings=8
				mesh=sphere
			"panel":mesh=QuadMesh.new()
			"cube","rounded":
				var box:=BoxMesh.new()
				if shape=="rounded":
					box.subdivide_depth=11
					box.subdivide_height=11
					box.subdivide_width=11
				mesh=box
			_:
				var cyl:=CylinderMesh.new()
				cyl.radial_segments=int(shape.substr(1))
				cyl.rings=0
				cyl.height=1.
				if shape.begins_with("p"):cyl.top_radius=0.
				mesh=cyl
		primitives[shape]=mesh
	return primitives[shape]

func piece(shape:String,pos:Vector3,dims:Vector3,col:String,finish:=0,rot:=Vector3.ZERO,root:Node3D=null)->MeshInstance3D:
	var geom:=primitive(shape)
	var material:=mat(col,finish)
	var pose:=Transform3D(Basis.from_euler(rot)*Basis.from_scale(dims),pos)
	if batching and root==null:
		var key:=shape+"_"+col+str(finish)
		if not batch.has(key):batch[key]=[geom,material,[]]
		batch[key][2].append(pose)
		return null
	var obj:=MeshInstance3D.new()
	obj.mesh=geom
	obj.material_override=material
	obj.transform=pose
	(root if root else self).add_child(obj)
	return obj

func bake()->void:
	for entry in batch.values():
		var group:=MultiMeshInstance3D.new()
		var mm:=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=entry[0]
		mm.instance_count=entry[2].size()
		for i in mm.instance_count:mm.set_instance_transform(i,entry[2][i])
		group.multimesh=mm
		group.material_override=entry[1]
		add_child(group)
	batching=false
	batch.clear()

func box(pos:Vector3,dims:Vector3,col:String,finish:=0,rot:=Vector3.ZERO,root:Node3D=null)->MeshInstance3D:
	return piece("rounded" if finish==ROUND else "cube",pos,dims,col,finish,rot,root)

func wheel(pos:Vector3,diam:float,height:float,col:String,finish:=0,rot:=Vector3.ZERO,sides:=24,root:Node3D=null)->MeshInstance3D:
	return piece("c"+str(sides),pos,Vector3(diam,height,diam),col,finish,rot,root)

func jewel(pos:Vector3,size:float,col:String,finish:=0,root:Node3D=null)->MeshInstance3D:
	return piece("orb",pos,Vector3.ONE*size,col,finish,Vector3.ZERO,root)

func halo(pos:Vector3,size:float,col:String,energy:float=.5)->MeshInstance3D:
	var obj:=MeshInstance3D.new()
	var m:=ShaderMaterial.new()
	m.shader=GLOW
	m.set_shader_parameter("tint",Color(col))
	m.set_shader_parameter("strength",energy)
	obj.material_override=m
	obj.mesh=primitive("panel")
	obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(obj)
	obj.position=pos
	obj.scale=Vector3.ONE*size
	return obj
