class_name RulerFighter
extends PlayerInputSource
## A bot for every arena. It looks a moment ahead, tries out what could be done, and takes what works best.

const EVERY: int = 8
const FIRST_PART: int = 20
const AHEAD: int = 52

var boss: PieceModel
var _simulation: LevelSimulation
var _trial: LevelSimulation
var _steps: int = 0
var _axis: float = 0.0
var _hold: int = 0


func _init(level: LevelDefinition, simulation: LevelSimulation, config: PlayerMotionConfig) -> void:
	_simulation = simulation
	_trial = LevelSimulation.new(level, config)
	_trial.food_enabled = false
	for model: PieceModel in simulation.pieces.models:
		if model.spec.type != PieceTypes.FOOD:
			boss = model


func poll() -> PlayerIntent:
	var jumps: bool = false
	if _steps % EVERY == 0:
		jumps = _decide()
		if jumps:
			_hold = 30
	_steps += 1
	_hold -= 1
	return PlayerIntent.new(_axis, jumps, _hold > 0)


func _decide() -> bool:
	var best: float = -INF
	var best_jump: bool = false
	var best_axis: float = 0.0
	for first: float in [0.0, -1.0, 1.0]:
		for jump_at: int in [-1, 0, 16]:
			for second: float in [first, -first] if first != 0.0 else [0.0, -1.0, 1.0]:
				var value: float = _try_out(first, second, jump_at)
				if value > best:
					best = value
					best_axis = first
					best_jump = jump_at == 0
	_axis = best_axis
	return best_jump


func _try_out(first: float, second: float, jump_at: int) -> float:
	_trial.copy_state(_simulation)
	var other: PieceModel = _trial.pieces.models[_simulation.pieces.models.find(boss)]
	var health: int = _get_health(other)
	for index: int in AHEAD:
		var is_holding: bool = index >= jump_at and jump_at >= 0 and index < jump_at + 30
		_trial.step(PlayerIntent.new(first if index < FIRST_PART else second, index == jump_at, is_holding or (_hold > index and jump_at < 0)))
		if _trial.is_dead():
			return -10000.0 + index
		if _get_health(other) < health:
			return 10000.0 - index
	var gap: float = absf(_trial.probe.feet.x - other.rect.get_center().x)
	if _is_open(other):
		return -gap
	# Otherwise the middle is a good place, and not too close to the ruler.
	return -absf(_trial.probe.feet.x - Playfield.SCREEN.x * 0.6) * 0.2 - maxf(260.0 - gap, 0.0)


func _get_health(model: PieceModel) -> int:
	return (model as BossModel).health if model is BossModel else (model as RulerModel).health


func _is_open(model: PieceModel) -> bool:
	return (model as BossModel).state == BossModel.State.DIZZY if model is BossModel else (model as RulerModel).is_open()
