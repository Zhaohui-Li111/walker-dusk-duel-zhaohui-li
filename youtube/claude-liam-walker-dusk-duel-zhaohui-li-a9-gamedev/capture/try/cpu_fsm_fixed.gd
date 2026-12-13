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
# TODO exercise 1: -1 is not a State. Which state should the machine be in before its first tick?
var state: int = State.IDLE
# <<< EXERCISE 1a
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
## TODO exercise 1: this is the FSM's update function. It should
##   - count the call in `reads`, and count `cooldown` down by one (never below 0);
##   - if `state` is not one of State.values(): count it in `errors`, push_error() it, go back to
##     IDLE and return an empty Intent at once;
##   - otherwise, when `ticks_to_decision` has reached 0, call _decide(f); count
##     `ticks_to_decision` down by one; and return the current state's action, _act(f).
func read(f: Fighter) -> Intent:
	reads += 1
	cooldown = maxi(cooldown - 1, 0)
	if not State.values().has(state):
		errors += 1
		push_error("CpuFsm: illegal state %s; back to IDLE" % [state])
		state = State.IDLE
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
## TODO exercise 2: replace the last line with the rules, in priority order, so that exactly one
## _enter() runs. What you can read: `dist` (below), `o.is_attacking()`, `o.state` ("block", ...),
## `f.health` against Fighter.MAX_HEALTH * LOW_HEALTH, `cooldown` (0 = kick ready) and `last_move()`
## (the last APPROACH or RETREAT, for the buffer between RETREAT_LINE and APPROACH_LINE). Roll a
## chance with `rng.randf() < chance`, only where a rule needs it.
func _decide(f: Fighter) -> void:
	var o := f.opponent
	var dist := absf(o.position.x - f.position.x)
	_enter(State.IDLE, "TODO exercise 2", dist)
# <<< EXERCISE 2


# >>> EXERCISE 3: entering a state, and each state's action
## TODO exercise 3: entering BLOCK should hold it for BLOCK_TICKS, and entering KICK should mark one
## kick press as pending. (Starting the kick cooldown is given: rule 2 in exercise 2 needs it.)
func _enter(next: int, why: String, dist: float) -> void:
	state = next
	reason = why
	ticks_to_decision = DECISION_TICKS
	if next == State.KICK:
		cooldown = KICK_COOLDOWN
	history.append({"read": reads - 1, "state": next, "reason": why, "dist": dist})


## The current state's action for this tick.
## TODO exercise 3: fill the Intent for the current state (see the table at the top of the file).
func _act(f: Fighter) -> Intent:
	return Intent.new()
# <<< EXERCISE 3
