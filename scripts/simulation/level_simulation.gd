class_name LevelSimulation
extends RefCounted
## Plays a level by the rules: player movement, solid blocks, thorns and moving pieces, without any scene.
##
## The game shows what happens here, and the route finder searches in it. So a level that was proven finishable
## is finishable in the game, by definition.

const DELTA: float = 1.0 / 60.0
const HALF_WIDTH: float = PlayerProbe.SIZE.x * 0.5
const HEIGHT: float = PlayerProbe.SIZE.y
const DEATH_Y: float = Playfield.SCREEN.y + Playfield.CELL
const CAUSE_FALL := &"fall"
const CAUSE_THORNS := &"thorns"
const CAUSE_PIECE := &"piece"
## How far below a surface the feet may be and still land on it.
const LANDING_TOLERANCE: float = 8.0
const NO_RECTS: Array[Rect2] = []

var pieces: PieceGroup
var motor: PlayerMotor
var probe := PlayerProbe.new()
var perks := PlayerPerks.new()
## The route finder turns food off, so that no level depends on it.
var food_enabled: bool = true
## Whether a shield was used up in this step.
var was_hit: bool = false
## Why the player died, or empty.
var cause: StringName = &""
## Downward speed at the moment of landing in this step, otherwise 0.
var landing_speed: float = 0.0

var _solids: Dictionary[int, Array] = {}
var _spikes: Dictionary[int, Array] = {}
var _width: float


func _init(level: LevelDefinition, config: PlayerMotionConfig) -> void:
	motor = PlayerMotor.new(config)
	pieces = PieceGroup.new(level.pieces)
	_width = level.columns * Playfield.CELL
	for platform: PlatformSpec in level.platforms:
		_index(_solids, Playfield.to_pixels(platform.cells))
	for cells: Rect2i in level.spikes:
		_index(_spikes, SpikeShape.get_deadly_area(cells))
	place(Playfield.floor_point(level.spawn))


func place(feet: Vector2) -> void:
	probe.feet = feet
	probe.velocity = Vector2.ZERO
	probe.on_floor = true
	motor.reset()
	pieces.reset()
	perks.reset()
	was_hit = false
	cause = &""
	landing_speed = 0.0


func is_dead() -> bool:
	return cause != &""


func copy_state(from: LevelSimulation) -> void:
	probe.feet = from.probe.feet
	probe.velocity = from.probe.velocity
	probe.on_floor = from.probe.on_floor
	cause = from.cause
	motor.copy_state(from.motor)
	pieces.copy_state(from.pieces)


func step(intent: PlayerIntent) -> void:
	var carrier: PieceModel = _find_carrier()
	var carrier_position: Vector2 = carrier.rect.position if carrier != null else Vector2.ZERO
	was_hit = false
	perks.step(DELTA)
	pieces.is_player_safe = perks.is_safe()
	pieces.is_player_shining = perks.star_time > 0.0
	pieces.step(probe, DELTA)
	if pieces.contact == PieceModel.Contact.KILL and not _absorb_hit():
		cause = CAUSE_PIECE
		return
	if carrier != null:
		probe.feet += carrier.rect.position - carrier_position
	if pieces.contact == PieceModel.Contact.BOUNCE:
		motor.launch(pieces.bounce_speed)
		probe.on_floor = false
	motor.can_air_jump = perks.float_time > 0.0
	_move(motor.step(intent, probe.on_floor, DELTA) * DELTA)
	motor.velocity = probe.velocity
	if probe.feet.y > DEATH_Y:
		cause = CAUSE_FALL
	elif _touches_spikes() and not perks.is_safe() and not _absorb_hit():
		cause = CAUSE_THORNS
	if food_enabled:
		for reward: StringName in pieces.rewards:
			perks.apply(reward)


func _absorb_hit() -> bool:
	was_hit = perks.absorb_hit()
	return was_hit


func _move(motion: Vector2) -> void:
	probe.velocity = motion / DELTA
	probe.on_floor = false
	landing_speed = 0.0
	probe.feet.x = clampf(probe.feet.x + motion.x, HALF_WIDTH, _width - HALF_WIDTH)
	for block: Rect2 in _get_blocks():
		_push_aside(block)
	for model: PieceModel in pieces.close:
		if model.is_solid():
			_push_aside(model.rect)
	var old_y: float = probe.feet.y
	probe.feet.y += motion.y
	for block: Rect2 in _get_blocks():
		_stop_at(block, old_y, motion.y)
	for model: PieceModel in pieces.close:
		var is_in_way: bool = model.is_solid()
		if not is_in_way and motion.y < 0.0 and model.catches_head():
			is_in_way = old_y - HEIGHT >= model.rect.end.y - 1.0
		if is_in_way and _stop_at(model.rect, old_y, motion.y):
			pieces.bump(model)


func _push_aside(solid: Rect2) -> void:
	if _overlaps(solid):
		probe.feet.x = solid.position.x - HALF_WIDTH if probe.feet.x < solid.get_center().x else solid.end.x + HALF_WIDTH
		probe.velocity.x = 0.0


## Lands on a solid or stops below it. Returns whether the head hit it.
func _stop_at(solid: Rect2, old_y: float, fall: float) -> bool:
	# Standing exactly on a surface is contact too.
	if fall >= 0.0 and old_y <= solid.position.y + LANDING_TOLERANCE and probe.feet.y >= solid.position.y - 0.01 and _overlaps_x(solid):
		probe.feet.y = solid.position.y
		landing_speed = maxf(landing_speed, fall / DELTA)
		probe.velocity.y = 0.0
		probe.on_floor = true
	elif fall < 0.0 and _overlaps(solid):
		probe.feet.y = solid.end.y + HEIGHT
		probe.velocity.y = 0.0
		return true
	return false


func _get_blocks() -> Array[Rect2]:
	var found: Array[Rect2] = []
	for column: int in range(_column(probe.feet.x - HALF_WIDTH), _column(probe.feet.x + HALF_WIDTH) + 1):
		for solid: Rect2 in _solids.get(column, NO_RECTS):
			found.append(solid)
	return found


func _find_carrier() -> PieceModel:
	if probe.on_floor:
		for model: PieceModel in pieces.models:
			if model.is_solid() and probe.is_standing_on(model.rect):
				return model
	return null


func _touches_spikes() -> bool:
	for column: int in range(_column(probe.feet.x - HALF_WIDTH), _column(probe.feet.x + HALF_WIDTH) + 1):
		for area: Rect2 in _spikes.get(column, NO_RECTS):
			if _overlaps(area):
				return true
	return false


func _overlaps(area: Rect2) -> bool:
	return _overlaps_x(area) and probe.feet.y > area.position.y + 0.01 and probe.feet.y - HEIGHT < area.end.y - 0.01


func _overlaps_x(area: Rect2) -> bool:
	return probe.feet.x + HALF_WIDTH > area.position.x + 0.01 and probe.feet.x - HALF_WIDTH < area.end.x - 0.01


func _index(target: Dictionary[int, Array], area: Rect2) -> void:
	for column: int in range(_column(area.position.x), _column(area.end.x - 0.01) + 1):
		if not target.has(column):
			var fresh: Array[Rect2] = []
			target[column] = fresh
		target[column].append(area)


func _column(x: float) -> int:
	return floori(x / Playfield.CELL)
