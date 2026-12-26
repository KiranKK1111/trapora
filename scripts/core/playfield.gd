class_name Playfield
extends RefCounted
## The grid levels are built on. A level is one screen tall and as wide as it needs to be.

const CELL: int = 60
## Columns visible on a 16:9 screen.
const SCREEN_COLUMNS: int = 32
const ROWS: int = 18
## Rows at the bottom kept free of gameplay, so touch controls cover nothing important.
const CONTROL_BAND_ROWS: int = 4
## The lowest row the player can stand on top of.
const FLOOR_ROW: int = ROWS - CONTROL_BAND_ROWS
const SCREEN := Vector2(SCREEN_COLUMNS * CELL, ROWS * CELL)


static func to_pixels(cells: Rect2i) -> Rect2:
	return Rect2(cells.position * CELL, cells.size * CELL)


## The point where something standing in [param cell] touches the floor.
static func floor_point(cell: Vector2i) -> Vector2:
	return Vector2((cell.x + 0.5) * CELL, (cell.y + 1.0) * CELL)
