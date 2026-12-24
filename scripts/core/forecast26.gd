extends RefCounted

# A forecast is tied to one immutable decision. Render changes retire it.
# All rolls use copies and their own streams, including item rolls (Joker).
const Run=preload("res://scripts/core/run.gd")
const SAMPLES:=120

var hot:=false
var current:=0.
var removed:=0.
var loss:=0.
var odds:Dictionary={}
var exact:=false
var count:=0
var done:=0
var busts:=0
var improved:=0
var kills:=0
var _state:Dictionary
var _hand:Dictionary
var _free:Array[int]=[]
var _joker_states:Array[int]=[]
var _probe:Run
var _rows:Array[int]=[]

func _init(r:Run,all_in:bool=false)->void:
	if not r.choosing():return
	hot=not r.can_roll()
	if hot and (all_in or not r.can_roll(true)):return
	var hit:=r.forecast()
	current=hit.net
	removed=hit.removed
	_state=r.s.duplicate(true)
	_state.streams=Run.D.streams("FORECAST26")
	_hand=r.preview.duplicate(true)
	# Reuse this runner. The starting hand is already resolved, so avoid
	# scoring it again (especially expensive with several wild dice).
	_probe=Run.new("FORECAST26")
	if all_in:_state.wager26=true
	var held:int=r.frozen_mask() if hot else _state.held
	for i in _state.values.size():
		if not held&(1<<i):_free.append(i)
	if not hot:
		odds=Run.Risk.odds(_state,r.next_risk())
		if r.insured() or Run.S.Res19.protected_roll(_state,_hand):odds.misses=0
	if not odds or odds.misses>0:loss=Run.Risk.loss(_state)
	if Run.K.joker_available(_state,true,Run.D.relics(_state)):
		_joker_states=joker_draws(_free.size())
	var outcomes:=int(pow(6,_free.size()))*maxi(1,_joker_states.size())
	count=mini(SAMPLES,outcomes)
	exact=count==outcomes
	# A fixed sample without replacement. Never peek at the run's future.
	var rng:=RandomNumberGenerator.new()
	rng.seed=26021
	var chosen:={}
	for j in count:
		var row:=j
		if not exact:
			row=rng.randi_range(0,outcomes-1)
			while chosen.has(row):row=rng.randi_range(0,outcomes-1)
			chosen[row]=true
		_rows.append(row)

# One private item-stream state per possible Joker slot. The copied roll
# still calls the same after_roll logic as the real game.
static func joker_draws(n:int)->Array[int]:
	var states:Array[int]=[]
	var seen:={}
	var sample:={"streams":Run.D.streams("FORECAST26_JOKER")}
	while states.size()<n:
		var before:int=sample.streams.items
		var slot:=Run.D.rand(sample,"items",n)
		if seen.has(slot):continue
		seen[slot]=true
		states.append(before)
	return states

# One or more outcomes per frame. A zero budget evaluates a single row.
func step(budget_usec:int=2500)->bool:
	var deadline:=Time.get_ticks_usec()+budget_usec
	while done<count:
		var row:=_rows[done]
		var faces:Array=_state.faces.duplicate()
		for i in _free:
			faces[i]=row%6
			row=floori(row/6.)
		_probe.s=_state.duplicate(true)
		_probe.preview=_hand
		if _joker_states:_probe.s.streams.items=_joker_states[row]
		_probe.roll(hot,faces,odds)
		if _probe.choosing():
			var hit:=_probe.forecast()
			improved+=int(hit.net>current)
			kills+=int(hit.hp.max()<=0.)
		else:busts+=1
		done+=1
		if Time.get_ticks_usec()>=deadline:break
	return done==count
