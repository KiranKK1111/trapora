class_name PieceSpec
extends Resource
## One moving or reacting part of a level. What the values mean depends on the type.

## When the piece is there. A lap can change once the player has died in it, so remembering a trick is not enough.
enum Round { ALWAYS, FIRST, AGAIN }

@export var type: StringName
@export var round: Round = Round.ALWAYS
@export var cells: Rect2i
## Movement or reach in cells.
@export var travel: Vector2i
## Duration of a cycle in tenths of a second.
@export var period: int
## Starting point in the cycle, in percent.
@export var phase: int
## Which behaviour or content, for types that have several.
@export var variant: StringName
## Distance in pixels at which the piece notices the player.
@export var reach: int


static func create(p_type: StringName, p_cells: Rect2i, p_travel: Vector2i = Vector2i.ZERO, p_period: int = 0, p_phase: int = 0,
		p_variant: StringName = &"", p_reach: int = 0) -> PieceSpec:
	var spec := PieceSpec.new()
	spec.type = p_type
	spec.cells = p_cells
	spec.travel = p_travel
	spec.period = p_period
	spec.phase = p_phase
	spec.variant = p_variant
	spec.reach = p_reach
	return spec
