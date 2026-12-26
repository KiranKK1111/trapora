class_name SurpriseDeck
extends RefCounted
## The tricks of a level, in the order in which the [TrickBook] wants them played.

var _all: Array[Passage] = []
var _next: int = 0


func _init(tricks: Array[Passage]) -> void:
	_all = tricks


## The next trick. After the last one it begins again.
func draw() -> Passage:
	_next += 1
	return _all[(_next - 1) % _all.size()]


## A copy to try a lap with. The original stays as it is if the lap fails.
func copy() -> SurpriseDeck:
	var other := SurpriseDeck.new(_all)
	other._next = _next
	return other
