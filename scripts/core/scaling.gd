extends RefCounted

const D=preload("res://scripts/core/data.gd")
const P=preload("res://scripts/core/numbers.gd")

# Every build sees the same scenarios. Each physical side occurs once per
# block of six, even when two faces have the same pip value.
const SAMPLES:=36
static var _throws:Array[Array]=[]

static func throws()->Array[Array]:
	if _throws:return _throws
	var rng:=RandomNumberGenerator.new()
	rng.seed=21073
	for block in range(0,2*SAMPLES,6):
		for j in 6:_throws.append([])
		for die in 5:
			var faces:=[0,1,2,3,4,5]
			for j in 6:
				_throws[block+j].append(faces.pop_at(rng.randi_range(0,5-j)))
	return _throws

# Flexible hands enumerate all legal substitutions. Limit the number of
# whole blocks for rare builds with two or more wild faces per throw on average.
static func sample_count(dice:Array)->int:
	var wild:=0
	for die in dice:wild+=die.etch.count(5)+die.etch.count(10)
	if wild>=18:return 6
	if wild>=12:return 12
	return SAMPLES

static func power(scores:Array[float])->float:
	scores.sort()
	# Nearest-rank percentiles. Use Points arithmetic for encoded large scores.
	var median:=scores[ceili(scores.size()*.5)-1]
	var upper:=scores[ceili(scores.size()*.75)-1]
	return P.add(P.mul(median,.7),P.mul(upper,.3))

static func reference_power(stage:int)->float:
	var curve:Array=D.balance.adaptation.reference
	var last:float=curve[mini(stage,curve.size())-1]
	if stage<=curve.size():return last
	return P.mul(last,P.power(D.balance.endless,stage-curve.size()))

static func factor(power_score:float,expected:float)->float:
	var config:Dictionary=D.balance.adaptation
	if power_score<=0.:return config.min_factor
	var delta:=P.exponent(power_score)-P.exponent(expected)
	var exponent:float=config.alpha*delta
	if exponent<=P.exponent(config.min_factor):return config.min_factor
	if exponent>=P.exponent(config.max_factor):return config.max_factor
	return pow(10.,exponent)

static func at(s:Dictionary,stage:int)->float:
	var snapshot:Dictionary=s.get("adaptation",{})
	return snapshot.factor if snapshot.get("stage",0)==stage else 1.
