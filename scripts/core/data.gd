class_name Data
extends RefCounted

static var balance: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://resources/balance.json"))
static var items: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://resources/items.json"))
static var specs: Dictionary = {}

# Keep the test selection distinct in saves and history. All gameplay uses
# the same zero-based difficulty index as a regular level 4 run.
const TEST_DIFFICULTY:=5
# Separate IDs preserve the rules of existing runs, daily seeds and replays.
const FIRST_ASCENT:=6
const ASCENT_LEVELS:=5

static func ascent(selection:int)->int:
	if selection < FIRST_ASCENT or selection >= FIRST_ASCENT + ASCENT_LEVELS:return 0
	return selection - FIRST_ASCENT + 1

static func difficulty_index(selection:int)->int:
	return 3 if selection==TEST_DIFFICULTY or ascent(selection)>0 else selection

# The primary material sets the family. Forge effects never add a second one.
const FAMILIES=[0,1,1,2,2,1,2,3,2,2,4,4,3,3,2,3,2,2,4,4,4,5,3,4,5,5]

static func family(trait_id:int)->int:
	return FAMILIES[trait_id] if trait_id>=0 and trait_id<FAMILIES.size() else 0

static func effects(key: String) -> Array:
	if not specs.has(key):
		var parsed := []
		for part in items[key].effect.split(","):
			if part[0] in ["b","m","x","y"] and part.substr(1,1).is_valid_int():
				var fields: PackedStringArray = part.split(":")
				# Optional third field caps only this effect, not the shared counter.
				parsed.append([part[0],float(fields[0].substr(1)),
					fields[1] if fields.size()>1 else "always",int(fields[2]) if fields.size()>2 else 0])
		specs[key]=parsed
	return specs[key]

static func die(id: int) -> Dictionary:
	return {"id":id,"faces":[1,2,3,4,5,6],"bonus":[0,0,0,0,0,0],"mult":[0,0,0,0,0,0],"points":0,"etch":[0,0,0,0,0,0],"fused":0,"trait_id":0,"growth":0}

static func edited(d: Dictionary) -> bool:
	return d.etch != [0,0,0,0,0,0] or d.trait_id != 0 or d.points != 0 or d.faces != [1,2,3,4,5,6] or d.bonus != [0,0,0,0,0,0] or d.mult != [0,0,0,0,0,0]

static func relics(s: Dictionary) -> Array:
	var ids: Array = s.active.duplicate()
	ids.erase(s.muted)
	ids.sort()
	return ids

static func face(s: Dictionary, i: int, f: int) -> int:
	var v: int = s.dice[i].faces[f]
	if s.rule == 8 and v != f+1: return (v-1+s.shift)%6+1
	return v

static func rand(s: Dictionary, stream: String, n: int) -> int:
	var gen := RandomNumberGenerator.new()
	gen.state=s.streams[stream]
	var result := gen.randi_range(0,maxi(n-1,0))
	s.streams[stream]=gen.state
	return result

static func streams(key: String) -> Dictionary:
	var result := {}
	for stream in ["map","dice","shop","reward","challenge","items","events","gamble"]:
		var gen := RandomNumberGenerator.new()
		gen.seed=(key+"/"+stream).sha256_text().left(15).hex_to_int()
		result[stream]=gen.state
	return result
