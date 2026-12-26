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
	SWAY, ## Moves or confuses the player, see [method get_push] and [method is_mirror].
	REWIND, ## Sends the player back to the lap before.
}

var spec: PieceSpec
## Current area in pixels.
var rect: Rect2
## Something worth hearing or seeing that happened in this step, or empty.
var event: StringName
## What the player gets when the piece is collected or bumped open.
var reward: StringName

## Whether the piece takes part in the current round, see [enum PieceSpec.Round].
var is_present: bool = true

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
	return is_present and x > _from_x - distance and x < _to_x + distance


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


## Sideways speed that a bounce adds, or 0. The player cannot steer against it for a moment.
func get_kick() -> float:
	return 0.0


## Acceleration of a player inside the piece.
func get_push() -> Vector2:
	return Vector2.ZERO


## How fast the surface of the piece carries whoever stands on it sideways, in pixels per second.
func get_carry() -> float:
	return 0.0


## Where the piece puts the player in this step, or [constant Vector2.INF]. Only asked when there is an [member event].
func get_warp() -> Vector2:
	return Vector2.INF


## Whether left and right are swapped for a player inside the piece.
func is_mirror() -> bool:
	return false


## Two equal keys mean the piece will behave the same from here on. Lets the route finder skip repeats.
func get_state_key() -> int:
	return 0
