class_name StrollInput
extends PlayerInputSource
## Walks to the right by itself and jumps over steps and gaps. Only meant for easy ground.

const PACE: float = 0.62
const LOOK_AHEAD: float = 26.0
const HOLD_STEPS: int = 16

var _level: LevelDefinition
var _probe: PlayerProbe
var _hold: int = 0


func _init(level: LevelDefinition, probe: PlayerProbe) -> void:
	_level = level
	_probe = probe


func poll() -> PlayerIntent:
	_hold = maxi(_hold - 1, 0)
	var is_jump: bool = _probe.on_floor and _hold == 0 and _needs_jump()
	if is_jump:
		_hold = HOLD_STEPS
	return PlayerIntent.new(PACE, is_jump, _hold > 0)


func _needs_jump() -> bool:
	var ahead := Vector2i(floori((_probe.feet.x + PlayerProbe.SIZE.x * 0.5 + LOOK_AHEAD) / Playfield.CELL), roundi(_probe.feet.y / Playfield.CELL))
	return _is_solid(ahead - Vector2i(0, 1)) or not _is_solid(ahead)


func _is_solid(cell: Vector2i) -> bool:
	return _level.platforms.any(func(platform: PlatformSpec) -> bool: return platform.cells.has_point(cell))
