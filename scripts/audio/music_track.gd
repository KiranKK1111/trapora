class_name MusicTrack
extends Resource
## A song in three layers of equal timing. [SoundSystem] fades them in and out while they play together.

## Pads, bass and melody. Always audible.
@export var calm: AudioStream
## Drums and a running figure.
@export var drive: AudioStream
## High strings and a second voice.
@export var peak: AudioStream


func get_layers() -> Array[AudioStream]:
	return [calm, drive, peak]
