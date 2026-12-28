class_name PieceGroup
extends RefCounted
## Advances the pieces near the player and collects what they do to the player.

## Pieces farther away than this wait, which keeps long levels cheap.
const ACTIVE_DISTANCE: float = 1500.0
## Pieces within this distance can matter for the next moves.
const KEY_DISTANCE: float = 420.0
## Pieces within this distance can be touched.
const TOUCH_DISTANCE: float = 160.0

## The list of near pieces is renewed only after the player moved this far.
const NEAR_STEP: float = 300.0

var models: Array[PieceModel] = []
## The pieces the player could touch in this step.
var close: Array[PieceModel] = []
var contact: PieceModel.Contact = PieceModel.Contact.NONE
var bounce_speed: float = 0.0
## Sideways speed of the bounce, or 0.
var kick: float = 0.0
## Sum of what winds do to the player, and whether left and right are swapped.
var push: Vector2 = Vector2.ZERO
var is_mirrored: bool = false
## Where a piece put the player in this step, or [constant Vector2.INF].
var warp: Vector2 = Vector2.INF
## Who killed the player in this step, or null.
var killer: PieceModel
## Who hunts the player through the whole level, or null.
var hunter: DoomModel
## What the player got in this step.
var rewards: Array[StringName] = []
## Set these before each step.
var is_player_safe: bool = false
## Creatures lose on contact with a shining player.
var is_player_shining: bool = false

var _near: Array[PieceModel] = []
var _near_x: float = -INF


func _init(specs: Array[PieceSpec]) -> void:
	for spec: PieceSpec in specs:
		models.append(PieceTypes.create_model(spec))
		if models[-1] is DoomModel:
			hunter = models[-1]


## Pieces between the two x positions of [param known] show their other side, because the player has met them before.
func reset(known: Vector2 = Vector2.ZERO) -> void:
	push = Vector2.ZERO
	is_mirrored = false
	contact = PieceModel.Contact.NONE
	close.clear()
	rewards.clear()
	_near_x = -INF
	for model: PieceModel in models:
		model.event = &""
		model.reset()
		if model.spec.round != PieceSpec.Round.ALWAYS:
			var home: float = model.spec.cells.position.x * Playfield.CELL
			var is_known: bool = home >= known.x and home < known.y
			model.is_present = is_known == (model.spec.round == PieceSpec.Round.AGAIN)


func step(player: PlayerProbe, delta: float) -> void:
	contact = PieceModel.Contact.NONE
	killer = null
	close.clear()
	rewards.clear()
	warp = Vector2.INF
	push = Vector2.ZERO
	is_mirrored = false
	var player_rect: Rect2 = player.get_rect()
	for model: PieceModel in get_near(player.feet.x):
		if not model.is_near(player.feet.x, ACTIVE_DISTANCE):
			continue
		model.event = &""
		model.step(player, delta)
		if model.event != &"" and model.get_warp() != Vector2.INF:
			warp = model.get_warp()
		if model.is_near(player.feet.x, TOUCH_DISTANCE):
			close.append(model)
			if model.overlaps(player_rect):
				_touch(model, player)


## All pieces that can be active around an x position, and some more.
func get_near(x: float) -> Array[PieceModel]:
	if absf(x - _near_x) > NEAR_STEP:
		_near_x = x
		_near.clear()
		for model: PieceModel in models:
			if model.is_near(x, ACTIVE_DISTANCE + NEAR_STEP):
				_near.append(model)
	return _near


## Opens or reveals a piece that was hit from below.
func bump(model: PieceModel) -> void:
	model.reward = &""
	model.bump()
	if model.reward != &"":
		rewards.append(model.reward)


func copy_state(from: PieceGroup) -> void:
	push = from.push
	is_mirrored = from.is_mirrored
	for index: int in models.size():
		models[index].copy_state(from.models[index])


## Describes the pieces around the given position. Others are left out.
func get_state_key(x: float) -> int:
	var key: int = 17
	for model: PieceModel in models:
		if model.is_near(x, KEY_DISTANCE):
			key = (key * 31 + model.get_state_key()) & 0xFFFFFFFFFFFF
	return key


func _touch(model: PieceModel, player: PlayerProbe) -> void:
	match model.touch(player):
		PieceModel.Contact.COLLECT:
			rewards.append(model.reward)
		PieceModel.Contact.SWAY:
			push += model.get_push()
			is_mirrored = is_mirrored or model.is_mirror()
		PieceModel.Contact.BOUNCE:
			if contact != PieceModel.Contact.KILL:
				contact = PieceModel.Contact.BOUNCE
				bounce_speed = model.get_bounce_speed()
				kick = model.get_kick()
		PieceModel.Contact.REWIND:
			if not is_player_safe and contact == PieceModel.Contact.NONE:
				contact = PieceModel.Contact.REWIND
		PieceModel.Contact.KILL:
			if is_player_shining and model.defeat():
				return
			if not is_player_safe:
				killer = model
				contact = PieceModel.Contact.KILL
