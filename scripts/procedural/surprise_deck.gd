class_name SurpriseDeck
extends RefCounted
## Deals the tricks of a level. No trick comes back before all others have been played.

var _all: Array[Passage] = []
var _left: Array[Passage] = []


func _init(tricks: Array[Passage]) -> void:
	_all = tricks


func draw(random: SeededRandom) -> Passage:
	if _left.is_empty():
		_left = _all.duplicate()
	return _left.pop_at(random.between(0, _left.size() - 1))


## A copy to try a lap with. The original stays as it is if the lap fails.
func copy() -> SurpriseDeck:
	var other := SurpriseDeck.new(_all)
	other._left = _left.duplicate()
	return other


func take_from(other: SurpriseDeck) -> void:
	_left = other._left
