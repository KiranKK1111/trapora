@abstract
class_name PieceModel
extends RefCounted
## The rules of one level piece, without scene or physics dependency.
##
## The game and the route finder run the same models, so a level is tested against what is actually played.

enum Contact {
	NONE,
	KILL,
	BOUNCE, ## Throws the player up with [method get_bounce_speed].
	COLLECT, ## Gives the player [member reward].
}

var spec: PieceSpec
## Current area in pixels.
var rect: Rect2
## Something worth hearing or seeing that happened in this step, or empty.
var event: StringName
## What the player gets when the piece is collected or bumped open.
var reward: StringName

## The horizontal range the piece can ever be in.
var _from_x: float
var _to_x: float


func _init(p_spec: PieceSpec) -> void:
	spec = p_spec
	var home: Rect2 = Playfield.to_pixels(spec.cells)
	var shift: float = spec.travel.x * Playfield.CELL
	_from_x = home.position.x + minf(shift, 0.0)
	_to_x = home.end.x + maxf(shift, 0.0)
	reset()


## Returns to the exact initial state.
@abstract func reset() -> void


@abstract func step(player: PlayerProbe, delta: float) -> void


## Copies the changing values of a model with the same spec.
@abstract func copy_state(from: PieceModel) -> void


func is_near(x: float, distance: float) -> bool:
	return x > _from_x - distance and x < _to_x + distance


func is_solid() -> bool:
	return false


## Whether the player is close enough for [method touch].
func overlaps(player: Rect2) -> bool:
	return rect.intersects(player)


## Whether a rising head stops here although the piece is not solid.
func catches_head() -> bool:
	return false


## Called when the player's head hits the piece from below. May set [member reward].
func bump() -> void:
	pass


## Called when an invincible player touches a deadly piece. Returns whether that destroyed it.
func defeat() -> bool:
	return false


## Called when the player overlaps the piece. May change the piece, for example when it is stomped.
func touch(_player: PlayerProbe) -> Contact:
	return Contact.NONE


func get_bounce_speed() -> float:
	return 0.0


## Two equal keys mean the piece will behave the same from here on. Lets the route finder skip repeats.
func get_state_key() -> int:
	return 0
