class_name GrumpFighter
extends PlayerInputSource
## A plain bot for the arena: keeps away from leaps, jumps over charges, and stomps a dizzy Grump.

var boss: BossModel
var _simulation: LevelSimulation
var _width: float
var _hold: int = 0


func _init(level: LevelDefinition, simulation: LevelSimulation) -> void:
	_simulation = simulation
	_width = level.columns * Playfield.CELL
	for model: PieceModel in simulation.pieces.models:
		if model is BossModel:
			boss = model


func poll() -> PlayerIntent:
	var x: float = _simulation.probe.feet.x
	var is_standing: bool = _simulation.probe.on_floor
	var gap: float = x - boss.rect.get_center().x
	var axis: float = 0.0
	var jumps: bool = false
	match boss.state:
		BossModel.State.ABOVE:
			axis = 1.0
		BossModel.State.LEAPING:
			var target: float = boss._to
			axis = signf(x - target) if absf(x - target) > 1.0 else signf(gap)
			if (target < 420.0 and axis < 0.0) or (target > _width - 420.0 and axis > 0.0):
				axis = -axis
		BossModel.State.CHARGING:
			jumps = is_standing and signf(gap) == boss.facing and absf(gap) < 240.0
			axis = 0.0 if is_standing else -boss.facing
		BossModel.State.DIZZY:
			axis = -signf(gap) if absf(gap) > 14.0 else 0.0
			jumps = is_standing and absf(gap) < 190.0
		BossModel.State.HURT:
			axis = 1.0 if boss.rect.get_center().x < _width * 0.5 else -1.0
	if jumps:
		_hold = 40
	_hold -= 1
	return PlayerIntent.new(axis, jumps, _hold > 0)
