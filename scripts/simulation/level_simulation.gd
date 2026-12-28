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
## Ground that reaches the lower edge of the level goes on below it.
const ROOT_DEPTH: float = 300.0
const CAUSE_FALL := &"fall"
const CAUSE_THORNS := &"thorns"
const CAUSE_PIECE := &"piece"
## Not a death: the player is sent back to the lap before. For the route finder both mean that this way does not work.
const CAUSE_REWIND := &"rewind"
## How far below a surface the feet may be and still land on it.
const LANDING_TOLERANCE: float = 8.0
## How fast a rushing player runs up a wall.
const CLIMB_SPEED: float = 620.0
## Falling into water faster than this makes a splash.
const SPLASH_SPEED: float = 150.0
const EVENT_SPLASH := &"splash"
const EVENT_LEAVE := &"leave_water"
const NO_RECTS: Array[Rect2] = []

var pieces: PieceGroup
var motor: PlayerMotor
var probe := PlayerProbe.new()
var perks := PlayerPerks.new()
var strikes := PowerStrikes.new()
## The route finder turns food off, so that no level depends on it.
var food_enabled: bool = true
## Whether a hit cost one step of power in this step.
var was_hit: bool = false
## Whether a piece put the player somewhere else in this step.
var has_warped: bool = false
## Why the player died, or empty.
var cause: StringName = &""
## Downward speed at the moment of landing in this step, otherwise 0.
var landing_speed: float = 0.0
## Whether the player dived into the water or came out of it in this step, or empty.
var water_event: StringName = &""
## During the star rush a road of light carries the player across pits.
var is_on_light: bool = false
## Whether the highest power brought the player back from a fall in this step.
var has_risen: bool = false

## Height of the last ground the player stood on.
var _last_floor_y: float = 0.0
## The last place on lasting ground. Only known to somebody who can return to it.
var _safe_feet: Vector2
var _solids: Dictionary[int, Array] = {}
## The blocks of a column together with those of the next one.
var _pairs: Dictionary[int, Array] = {}
var _spikes: Dictionary[int, Array] = {}
## The water in each column.
var _waters: Dictionary[int, Rect2] = {}
var _width: float


func _init(level: LevelDefinition, config: PlayerMotionConfig) -> void:
	motor = PlayerMotor.new(config)
	pieces = PieceGroup.new(level.pieces)
	_width = level.columns * Playfield.CELL
	for platform: PlatformSpec in level.platforms:
		var solid: Rect2 = Playfield.to_pixels(platform.cells)
		if platform.cells.end.y == Playfield.ROWS:
			# Nobody swims below the ground.
			solid.size.y += ROOT_DEPTH
		_index(_solids, solid)
	for cells: Rect2i in level.spikes:
		_index(_spikes, SpikeShape.get_deadly_area(cells))
	for cells: Rect2i in level.waters:
		for column: int in range(cells.position.x, cells.end.x):
			_waters[column] = LevelDefinition.get_wet_area(cells)
	place(Playfield.floor_point(level.spawn))


## [param known] is the part of the level, in x positions, where the player has died before.
func place(feet: Vector2, kept_power: int = PlayerPerks.Power.NONE, known: Vector2 = Vector2.ZERO) -> void:
	probe.feet = feet
	probe.velocity = Vector2.ZERO
	probe.on_floor = true
	water_event = &""
	motor.reset()
	motor.depth = _get_depth()
	probe.in_water = motor.is_swimming()
	pieces.reset(known)
	perks.reset(kept_power)
	strikes.reset()
	is_on_light = false
	_last_floor_y = feet.y
	_safe_feet = feet
	was_hit = false
	cause = &""
	landing_speed = 0.0


func is_dead() -> bool:
	return cause != &""


## The piece that killed the player, or null for a fall and for thorns that are part of the level.
func get_killer() -> PieceModel:
	return pieces.killer if cause == CAUSE_PIECE else null


func copy_state(from: LevelSimulation) -> void:
	probe.feet = from.probe.feet
	probe.velocity = from.probe.velocity
	probe.on_floor = from.probe.on_floor
	probe.in_water = from.probe.in_water
	cause = from.cause
	motor.copy_state(from.motor)
	pieces.copy_state(from.pieces)


func step(intent: PlayerIntent) -> void:
	var carrier: PieceModel = _find_carrier()
	var carrier_position: Vector2 = carrier.rect.position if carrier != null else Vector2.ZERO
	was_hit = false
	has_risen = false
	perks.step(DELTA, not perks.is_rushing() or (probe.on_floor and _has_ground_below()))
	pieces.is_player_safe = perks.is_safe()
	pieces.is_player_shining = perks.is_rushing() or perks.has(PlayerPerks.Power.LEGEND)
	pieces.step(probe, DELTA)
	has_warped = pieces.warp != Vector2.INF and not perks.is_rushing()
	if has_warped:
		probe.feet = pieces.warp
		probe.on_floor = true
		motor.reset()
		carrier = null
	if pieces.contact == PieceModel.Contact.KILL and not _absorb_hit():
		cause = CAUSE_PIECE
		return
	if pieces.contact == PieceModel.Contact.REWIND:
		cause = CAUSE_REWIND
		return
	# A rush is too fast to be carried along, down into a pit for example.
	if carrier != null and not perks.is_rushing():
		probe.feet += carrier.rect.position - carrier_position + Vector2(carrier.get_carry() * DELTA, 0.0)
	# Nobody pushes a rushing player around.
	if pieces.contact == PieceModel.Contact.BOUNCE and not (perks.is_rushing() and pieces.kick != 0.0):
		motor.launch(pieces.bounce_speed, pieces.kick)
		probe.on_floor = false
	motor.can_air_jump = perks.has(PlayerPerks.Power.WINGS)
	motor.speed_scale = PlayerPerks.RUSH_SPEED if perks.is_rushing() else 1.0
	if not perks.is_rushing():
		if pieces.is_mirrored:
			intent = PlayerIntent.new(-intent.axis, intent.jump_pressed, intent.jump_held)
		if not probe.on_floor and not motor.is_swimming():
			motor.velocity += pieces.push * DELTA
	motor.drift = pieces.push
	_move(motor.step(intent, probe.on_floor, DELTA) * DELTA)
	if perks.is_rushing():
		_rush(intent.axis)
	elif probe.on_floor:
		_last_floor_y = probe.feet.y
	motor.velocity = probe.velocity
	_update_water()
	if perks.has(PlayerPerks.Power.PHOENIX):
		_remember_place()
	if probe.feet.y > DEATH_Y and not has_risen:
		cause = CAUSE_FALL
	elif _touches_spikes() and not perks.is_safe() and not _absorb_hit():
		cause = CAUSE_THORNS
	if food_enabled:
		for reward: StringName in pieces.rewards:
			perks.apply(reward)
		strikes.step(perks, probe, landing_speed, pieces, DELTA)


## Keeps the last safe place, and returns there from the depth for one step of power.
func _remember_place() -> void:
	if probe.feet.y > DEATH_Y:
		perks.absorb_hit()
		probe.feet = _safe_feet
		probe.velocity = Vector2.ZERO
		probe.on_floor = true
		motor.reset()
		has_warped = true
		has_risen = true
	elif probe.on_floor and not is_on_light and _has_ground_below() and not _touches_spikes():
		_safe_feet = probe.feet


func _update_water() -> void:
	# A rush is too fast to get wet.
	motor.depth = -1.0 if perks.is_rushing() else _get_depth()
	water_event = &""
	if motor.is_swimming() != probe.in_water:
		probe.in_water = motor.is_swimming()
		if absf(probe.velocity.y) > SPLASH_SPEED:
			water_event = EVENT_SPLASH if probe.in_water else EVENT_LEAVE


## How deep the feet are below the surface, or -1 where there is no water.
func _get_depth() -> float:
	var water: Rect2 = _waters.get(_column(probe.feet.x), Rect2())
	var depth: float = probe.feet.y - water.position.y
	return depth if water.has_area() and depth >= 0.0 else -1.0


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
		if model.is_solid() and not perks.is_rushing():
			_push_aside(model.rect)
	var old_y: float = probe.feet.y
	probe.feet.y += motion.y
	for block: Rect2 in _get_blocks():
		_stop_at(block, old_y, motion.y)
	for model: PieceModel in pieces.close:
		var is_in_way: bool = model.is_solid() and (motion.y >= 0.0 or not perks.is_rushing() or old_y - HEIGHT >= model.rect.end.y - 1.0)
		if not is_in_way and motion.y < 0.0 and model.catches_head():
			is_in_way = old_y - HEIGHT >= model.rect.end.y - 1.0
		if is_in_way and _stop_at(model.rect, old_y, motion.y):
			pieces.bump(model)


## Nothing stops a rush: walls are run up, and light carries the player where there is no ground.
func _rush(axis: float) -> void:
	is_on_light = false
	if probe.on_floor:
		_last_floor_y = probe.feet.y
	elif probe.velocity.y >= 0.0 and probe.feet.y >= _last_floor_y and not _has_ground_below():
		probe.feet.y = _last_floor_y
		probe.velocity.y = 0.0
		probe.on_floor = true
		is_on_light = true
	if axis != 0.0 and _is_at_wall(signf(axis)):
		probe.velocity.y = minf(probe.velocity.y, -CLIMB_SPEED)
		probe.on_floor = false


## The height of the ground below a place, or INF over a pit. For bodies that fall after the rules have ended.
func get_floor_at(x: float, from_y: float) -> float:
	var nearest: float = INF
	for block: Rect2 in _get_blocks():
		if block.position.y >= from_y - LANDING_TOLERANCE and x >= block.position.x and x <= block.end.x:
			nearest = minf(nearest, block.position.y)
	return nearest


## The height of the ground under the feet, or of the feet where there is none.
func get_floor_below() -> float:
	var nearest: float = INF
	for block: Rect2 in _get_blocks():
		if block.position.y >= probe.feet.y - LANDING_TOLERANCE and _overlaps_x(block):
			nearest = minf(nearest, block.position.y)
	return nearest if nearest < INF else probe.feet.y


func _has_ground_below() -> bool:
	var water: Rect2 = _waters.get(_column(probe.feet.x), Rect2())
	# Ground below the surface does not count for somebody who is above it.
	var is_above_water: bool = water.has_area() and probe.feet.y <= water.position.y + LANDING_TOLERANCE
	for block: Rect2 in _get_blocks():
		if block.position.y >= probe.feet.y - LANDING_TOLERANCE and _overlaps_x(block):
			if not is_above_water or block.position.y <= water.position.y:
				return true
	return false


func _is_at_wall(side: float) -> bool:
	var reach: float = probe.feet.x + side * (HALF_WIDTH + 2.0)
	for block: Rect2 in _solids.get(_column(reach), NO_RECTS):
		if reach > block.position.x and reach < block.end.x and probe.feet.y > block.position.y + 0.01 and probe.feet.y - HEIGHT < block.end.y:
			return true
	return false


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


## The blocks in the one or two columns the player covers. Asked for several times in every step, so pairs are kept.
func _get_blocks() -> Array[Rect2]:
	var from: int = _column(probe.feet.x - HALF_WIDTH)
	if from == _column(probe.feet.x + HALF_WIDTH):
		return _solids.get(from, NO_RECTS)
	if not _pairs.has(from):
		var found: Array[Rect2] = []
		found.append_array(_solids.get(from, NO_RECTS) as Array[Rect2])
		for solid: Rect2 in _solids.get(from + 1, NO_RECTS):
			if solid not in found:
				found.append(solid)
		_pairs[from] = found
	return _pairs[from]


func _find_carrier() -> PieceModel:
	if probe.on_floor:
		for model: PieceModel in pieces.get_near(probe.feet.x):
			if model.is_solid() and model.is_present and probe.is_standing_on(model.rect):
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
