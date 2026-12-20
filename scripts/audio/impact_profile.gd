extends RefCounted

# Cosmetic contact profiles. Trait identity comes from the die, never the active
# hand or its scoring rules (the material stays audible under a muted effect).
enum { BONE, METAL, CRYSTAL, GOLD, GEARS, FIRE, ARC, COSMIC }
const PROFILES:=[
	BONE, BONE, BONE, METAL, METAL, BONE, METAL, CRYSTAL, METAL, METAL,
	ARC, ARC, CRYSTAL, CRYSTAL, GEARS, CRYSTAL, GOLD, METAL, ARC, ARC,
	ARC, COSMIC, CRYSTAL, FIRE, COSMIC, COSMIC
]
# Relative mass, fraction of vertical speed retained, sliding speed on felt.
const RESPONSE:=[
	Vector3(1.00,.36,.63), Vector3(1.85,.23,.47), Vector3(.84,.47,.77),
	Vector3(2.08,.21,.54), Vector3(1.30,.29,.52), Vector3(1.17,.32,.61),
	Vector3(.91,.42,.68), Vector3(1.55,.27,.68)
]

static func for_die(die:Dictionary)->int:
	var index:int=die.get("trait_id",0)
	return PROFILES[index] if index>=0 and index<PROFILES.size() else BONE
