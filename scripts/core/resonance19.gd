extends RefCounted

const D=preload("res://scripts/core/data.gd")
enum Group { PLAIN, CRAFT, METAL, GEM, ENERGY, COSMOS }

# The only qualifying group is the one selected by the winning scoring subset.
static func tier(hand:Dictionary,group:int)->int:
	var bonus:Dictionary=hand.get("resonance",{})
	return bonus.count if bonus.get("family",0)==group else 0

static func protected_roll(s:Dictionary,hand:Dictionary)->bool:
	return tier(hand,Group.ENERGY)==5 and not s.fight.get("energy_spent",false)

# Only the protected throw needs a rollback snapshot. Keep this local to roll().
# A failed Hot Dice must also restore the temporary score, marks and counters.
static func prepare(s:Dictionary,hand:Dictionary)->Dictionary:
	if tier(hand,Group.ENERGY)<3:return {}
	return {"snapshot":s.duplicate(true)} if protected_roll(s,hand) else {"boost":true}

static func charge(s:Dictionary,energy:Dictionary)->void:
	if energy:s.fight.energy_bonus=3
	else:s.fight.erase("energy_bonus")

static func rescue(s:Dictionary,energy:Dictionary)->bool:
	if not energy.has("snapshot"):return false
	# Consume the actual roll, including any wild-card draw, to avoid repeating it.
	var old:Dictionary=energy.snapshot
	old.streams=s.streams
	old.stats.rolls=s.stats.rolls
	old.side.rolls=s.side.rolls
	old.fight.energy_spent=true
	s.merge(old,true)
	return true

# Settlement only. The material bonus cannot modify the score of this strike.
static func craft(s:Dictionary,hand:Dictionary)->int:
	var count:=tier(hand,Group.CRAFT)
	if count<3:return 0
	if count==5:
		var slot:=D.rand(s,"items",30)
		var die:=floori(slot/6.)
		var face:=slot%6
		s.dice[die].bonus[face]+=30
	return 1
