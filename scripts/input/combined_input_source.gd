class_name CombinedInputSource
extends PlayerInputSource
## Merges several sources. The strongest direction wins.

var _sources: Array[PlayerInputSource]


func _init(sources: Array[PlayerInputSource]) -> void:
	_sources = sources


func poll() -> PlayerIntent:
	var merged := PlayerIntent.new()
	for source: PlayerInputSource in _sources:
		var intent: PlayerIntent = source.poll()
		if absf(intent.axis) > absf(merged.axis):
			merged.axis = intent.axis
		merged.jump_pressed = merged.jump_pressed or intent.jump_pressed
		merged.jump_held = merged.jump_held or intent.jump_held
	return merged
