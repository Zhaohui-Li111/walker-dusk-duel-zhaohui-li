class_name CpuFsm
extends RefCounted
## Aotake's CPU opponent as a finite state machine (A9). It replaces CpuController in the game;
## CpuController stays unchanged for its own tests (CHANGE-BRIEF.md, option B).
##
## The FSM has one current state. Every DECISION_TICKS ticks it evaluates the transition rules in a
## fixed priority order and moves to exactly one state; between decisions it keeps the state and
## repeats that state's action. BLOCK is held for BLOCK_TICKS (two decision periods).
##
##   state     action written to the Intent
##   IDLE      nothing (round start: held one decision period)
##   APPROACH  walk toward the opponent
##   RETREAT   walk away from the opponent
##   BLOCK     hold block
##   KICK      press kick once, on the decision tick that enters KICK
##
## Transition rules, in priority order (CHANGE-BRIEF.md, Revisions 2-4, 7 and 8; distances are origin
## to origin, in px):
##   1  opponent attacking, within FAR (150): BLOCK with the block chance, else fall through
##   2  own health low (< 25 %), kick cooling down, near (< 30): RETREAT
##   3  far (> 150): APPROACH
##      middle (> 90 to 150): opponent blocking and kick ready: KICK with the kick chance, else
##                            APPROACH; any other opponent state: APPROACH
##      buffer (30-90): kick ready and opponent not attacking: KICK with the kick chance; otherwise,
##                      and on a failed roll, the last movement state (APPROACH or RETREAT)
##      near (< 30): kick ready and opponent not attacking: KICK with the kick chance, else RETREAT;
##                   otherwise: RETREAT
## Two lines, not one: P2 starts retreating inside 30 px and approaching outside 90 px, so it
## does not flip at a single line (Revision 7; 30 / 90 px since Revision 8).
## Chances: block 0.55 (0.75 at low health), kick 0.5 (0.3 at low health). Kick cooldown 40 ticks.
##
## The FSM reads the fighters and writes only the Intent it returns. Everything it decides is kept
## in `history` for the debug view and the tests to read.

enum State { IDLE, APPROACH, RETREAT, BLOCK, KICK }

const DECISION_TICKS := 10
const BLOCK_TICKS := 20
const RETREAT_LINE := 30.0       # nearer than this: near (retreat)
const APPROACH_LINE := 90.0      # farther than this: middle (approach)
const FAR := 150.0
const LOW_HEALTH := 0.25           # fraction of Fighter.MAX_HEALTH
const BLOCK_CHANCE := 0.55
const BLOCK_CHANCE_LOW := 0.75
const KICK_CHANCE := 0.5
const KICK_CHANCE_LOW := 0.3
const KICK_COOLDOWN := 40

var rng := RandomNumberGenerator.new()
# >>> EXERCISE 1a: the state the FSM starts in
var state: int = State.IDLE
# <<< EXERCISE 1a
## A10 (brief A4): read-only view of `state`, which A10's tests read instead of internals.
## Assigning it changes nothing and logs an error; `state` stays the one variable the FSM writes.
var current_state: int:
	get:
		return state
	set(_value):
		push_error("CpuFsm.current_state is read-only; the assignment was ignored")
var reason := "round start"        # the rule that chose the current state
var ticks_to_decision := DECISION_TICKS
var cooldown := 0                  # ticks until the next kick may be chosen
var reads := 0                     # read() calls so far (one per fight tick)
var errors := 0                    # illegal states met
var history := []                  # one entry per decision: {read, state, reason, dist}
var _kick_pending := false


func _init(seed_value := 7270) -> void:
	rng.seed = seed_value


# >>> EXERCISE 1b: read(), the update function
## Called by the fighter once per fight tick.
func read(f: Fighter) -> Intent:
	reads += 1
	cooldown = maxi(cooldown - 1, 0)
	if not State.values().has(state):
		errors += 1
		push_error("CpuFsm: illegal state %s; back to IDLE" % [state])
		state = State.IDLE
		reason = "illegal state"
		_kick_pending = false
		ticks_to_decision = maxi(ticks_to_decision - 1, 0)
		return Intent.new()
	if ticks_to_decision <= 0:
		_decide(f)
	ticks_to_decision -= 1
	return _act(f)
# <<< EXERCISE 1b


static func state_name(s: int) -> String:
	return State.find_key(s) if State.values().has(s) else "ILLEGAL(%s)" % [s]


## The most recent APPROACH or RETREAT in `history` (this round), or APPROACH if there is none.
func last_move() -> int:
	for i in range(history.size() - 1, -1, -1):
		var s: int = history[i]["state"]
		if s == State.APPROACH or s == State.RETREAT:
			return s
	return State.APPROACH


# >>> EXERCISE 2: the transition rules
## Evaluates the rules once and enters exactly one state.
func _decide(f: Fighter) -> void:
	var o := f.opponent
	var dist := absf(o.position.x - f.position.x)
	var low := f.health < Fighter.MAX_HEALTH * LOW_HEALTH
	var block_chance := BLOCK_CHANCE_LOW if low else BLOCK_CHANCE
	var kick_chance := KICK_CHANCE_LOW if low else KICK_CHANCE
	var kick_ready := cooldown == 0
	var next := State.APPROACH
	var why := ""

	if o.is_attacking() and dist <= FAR and rng.randf() < block_chance:
		next = State.BLOCK
		why = "1 opponent attacking"
	elif low and not kick_ready and dist < RETREAT_LINE:
		next = State.RETREAT
		why = "2 low health, cooling down, near"
	elif dist > FAR:
		next = State.APPROACH
		why = "3 far"
	elif dist > APPROACH_LINE:
		if o.state == "block" and kick_ready and rng.randf() < kick_chance:
			next = State.KICK
			why = "3 middle, opponent blocking, kick"
		else:
			next = State.APPROACH
			why = "3 middle"
	elif dist >= RETREAT_LINE:
		if kick_ready and not o.is_attacking() and rng.randf() < kick_chance:
			next = State.KICK
			why = "3 buffer, chance to attack, kick"
		else:
			next = last_move()
			why = "3 buffer, keep moving"
	elif kick_ready and not o.is_attacking() and rng.randf() < kick_chance:
		next = State.KICK
		why = "3 near, chance to attack, kick"
	else:
		next = State.RETREAT
		why = "3 near, retreat"

	_enter(next, why, dist)
# <<< EXERCISE 2


# >>> EXERCISE 3: entering a state, and each state's action
func _enter(next: int, why: String, dist: float) -> void:
	state = next
	reason = why
	ticks_to_decision = BLOCK_TICKS if next == State.BLOCK else DECISION_TICKS
	if next == State.KICK:
		cooldown = KICK_COOLDOWN
		_kick_pending = true
	history.append({"read": reads - 1, "state": next, "reason": why, "dist": dist})


## The current state's action for this tick.
func _act(f: Fighter) -> Intent:
	var it := Intent.new()
	var toward := signf(f.opponent.position.x - f.position.x)
	match state:
		State.APPROACH:
			it.move = toward
		State.RETREAT:
			it.move = -toward
		State.BLOCK:
			it.block = true
		State.KICK:
			if _kick_pending:
				it.attack = "kick"
				_kick_pending = false
	return it
# <<< EXERCISE 3
