class_name Storage
extends RefCounted
const D=preload("res://scripts/core/data.gd")
static var prefix: String="user://"

static func save(name: String,data: Dictionary) -> bool:
	var path:=ProjectSettings.globalize_path(prefix+name)
	var file:=FileAccess.open(path+".tmp",FileAccess.WRITE)
	if not file: return false
	var bytes:=var_to_bytes(data)
	var hash_ctx:=HashingContext.new()
	hash_ctx.start(HashingContext.HASH_SHA256)
	hash_ctx.update(bytes)
	file.store_buffer(hash_ctx.finish())
	file.store_buffer(bytes)
	file.flush()
	var ok:=file.get_error()==OK
	file.close()
	if not ok: return false
	if FileAccess.file_exists(path) and read_file(path):
		if DirAccess.copy_absolute(path,path+".bak")!=OK: return false
	return DirAccess.rename_absolute(path+".tmp",path)==OK

static func read_file(path: String,version:int=0) -> Dictionary:
	if not FileAccess.file_exists(path): return {}
	var file:=FileAccess.open(path,FileAccess.READ)
	if not file or file.get_length()<36 or file.get_length()>64000000: return {}
	var check:=file.get_buffer(32)
	var bytes:=file.get_buffer(file.get_length()-32)
	var hash_ctx:=HashingContext.new()
	hash_ctx.start(HashingContext.HASH_SHA256)
	hash_ctx.update(bytes)
	if check!=hash_ctx.finish(): return {}
	var data=bytes_to_var(bytes)
	if data is Dictionary and data.get("version")== (version if version else D.balance.version): return data
	return {}

static func read(name: String) -> Dictionary:
	var data:=read_file(prefix+name)
	return data if data else read_file(prefix+name+".bak")

# Import profile metadata only. The previous run remains playable in its own version.
static func legacy_profile(base:String="user://v")->Dictionary:
	for version in [21,20,19,18,17,16,15,14,13,12,10,9,8,7]:
		for suffix in ["",".bak"]:
			var loaded:=read_file(base+str(version)+"_profile.dat"+suffix,version)
			if loaded:
				loaded.version=int(D.balance.version)
				return loaded
	return {}
