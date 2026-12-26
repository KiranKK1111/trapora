class_name FoodModel
extends PieceModel
## Something good to eat. The variant decides what it does; see [PlayerPerks].

const SIZE := Vector2(46.0, 46.0)

var is_eaten: bool


func reset() -> void:
	is_eaten = false
	var area: Rect2 = Playfield.to_pixels(spec.cells)
	rect = Rect2(Vector2(area.get_center().x - SIZE.x * 0.5, area.end.y - SIZE.y - 6.0), SIZE)


func step(_player: PlayerProbe, _delta: float) -> void:
	pass


func copy_state(from: PieceModel) -> void:
	is_eaten = (from as FoodModel).is_eaten


func overlaps(player: Rect2) -> bool:
	return not is_eaten and rect.intersects(player)


func touch(_player: PlayerProbe) -> Contact:
	is_eaten = true
	event = &"eat"
	reward = spec.variant
	return Contact.COLLECT
