class_name SoundCue
extends Resource
## One sound effect with its variations.

## One is picked at random each time, never the same twice in a row when there are several.
@export var variations: Array[AudioStream]
@export_range(-40.0, 6.0) var volume_db: float = 0.0
## 0.1 varies the pitch by up to 10 percent, so repeated sounds stay pleasant.
@export_range(0.0, 0.5) var pitch_variation: float = 0.05
