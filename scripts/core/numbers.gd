class_name Points
extends RefCounted

# Below LIMIT the payload is the value itself. Beyond it the excess encodes
# log10(value / LIMIT), keeping ordering and the save format simple.
const LIMIT := 1.0e15
const SCALE := 1.0e9
const LN10 := 2.302585092994046

static func exponent(v: float) -> float:
	return 15.0 + (v - LIMIT) / SCALE if v >= LIMIT else log(maxf(1e-100, v)) / LN10

static func from_log(e: float) -> float:
	return pow(10.0, e) if e < 15 else LIMIT + minf(e - 15, 1e100) * SCALE

static func add(a: float, b: float) -> float:
	if minf(a,b) <= 0: return maxf(0,maxf(a,b))
	if a + b < LIMIT: return a + b
	var x := exponent(maxf(a,b))
	return from_log(x + log(1.0 + pow(10, exponent(minf(a,b)) - x)) / LN10)

static func mul(a: float, b: float) -> float:
	if a <= 0 or b <= 0: return 0
	if maxf(a,b)<LIMIT and a * b < LIMIT: return a * b
	return from_log(exponent(a) + exponent(b))

static func power(factor: float, count: int) -> float:
	if count < 32 and factor <= 2: return pow(factor,count)
	return from_log(count * exponent(factor))

static func fmt(v: float) -> String:
	if v >= 1e12:
		var e := exponent(v)
		return "%.3fe+%d" % [pow(10,e-floor(e)), int(e)]
	if v < 1000: return str(int(v)) if v==floor(v) else String.num(v,2)
	var digits := str(int(v))
	var out := ""
	while digits.length() > 3:
		out = " " + digits.right(3) + out
		digits = digits.left(-3)
	return digits + out
