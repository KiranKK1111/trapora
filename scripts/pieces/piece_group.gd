class_name PieceGroup
extends RefCounted
## Advances the pieces near the player and collects what they do to the player.

## Pieces farther away than this wait, which keeps long levels cheap.
const ACTIVE_DISTANCE: float = 2000.0
## Pieces within this distance can matter for the next moves.
const KEY_DISTANCE: float = 420.0
## Pieces within this distance can be touched.
const TOUCH_DISTANCE: float = 160.0

var models: Array[PieceModel] = []
## The pieces the player could touch in this step.
var close: Array[PieceModel] = []
var contact: PieceModel.Contact = PieceModel.Contact.NONE
var bounce_speed: float = 0.0
## What the player got in this step.
var rewards: Array[StringName] = []
## Set these before each step.
var is_player_safe: bool = false
var is_player_shining: bool = false


func _init(specs: Array[PieceSpec]) -> void:
	for spec: PieceSpec in specs:
		models.append(PieceTypes.create_model(spec))


func reset() -> void:
	contact = PieceModel.Contact.NONE
	close.clear()
	rewards.clear()
	for model: PieceModel in models:
		model.event = &""
		model.reset()


func step(player: PlayerProbe, delta: float) -> void:
	contact = PieceModel.Contact.NONE
	close.clear()
	rewards.clear()
	var player_rect: Rect2 = player.get_rect()
	for model: PieceModel in models:
		if not model.is_near(player.feet.x, ACTIVE_DISTANCE):
			continue
		model.event = &""
		model.step(player, delta)
		if model.is_near(player.feet.x, TOUCH_DISTANCE):
			close.append(model)
			if model.overlaps(player_rect):
				_touch(model, player)


## Opens or reveals a piece that was hit from below.
func bump(model: PieceModel) -> void:
	model.reward = &""
	model.bump()
	if model.reward != &"":
		rewards.append(model.reward)


func copy_state(from: PieceGroup) -> void:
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
		PieceModel.Contact.BOUNCE:
			if contact != PieceModel.Contact.KILL:
				contact = PieceModel.Contact.BOUNCE
				bounce_speed = model.get_bounce_speed()
		PieceModel.Contact.KILL:
			if is_player_shining and model.defeat():
				return
			if not is_player_safe:
				contact = PieceModel.Contact.KILL
