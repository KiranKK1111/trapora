class_name SoundCue
extends Resource
## One sound effect with its variations.

## Where a sound belongs in the mix. Each channel has a bus of its own, see [SoundSystem].
enum Channel { MOVEMENT, TRAPS, INTERFACE, CINEMATIC }

## One is picked at random each time, never the same twice in a row when there are several.
@export var variations: Array[AudioStream]
@export var channel: Channel = Channel.TRAPS
@export_range(-40.0, 6.0) var volume_db: float = 0.0
## 0.1 varies the pitch by up to 10 percent, so repeated sounds stay pleasant.
@export_range(0.0, 0.5) var pitch_variation: float = 0.05
## Each time, the sound is quieter by up to this many decibels, so a row of steps is not a row of copies.
@export_range(0.0, 6.0) var volume_variation: float = 0.0
