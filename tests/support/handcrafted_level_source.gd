class_name HandcraftedLevelSource
extends LevelSource
## Serves a handcrafted sequence and starts over after the last one.

var _sequence: LevelSequence


func _init(sequence: LevelSequence) -> void:
	assert(not sequence.levels.is_empty(), "A level sequence needs at least one level")
	_sequence = sequence


func get_level(number: int) -> LevelDefinition:
	return _sequence.levels[posmod(number - 1, _sequence.levels.size())]
