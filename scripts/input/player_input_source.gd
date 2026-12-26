@abstract
class_name PlayerInputSource
extends RefCounted
## Anything that can drive the player: touch, keyboard, a test script or a replay.


## Called exactly once per physics step. Consumes pending jump presses.
@abstract func poll() -> PlayerIntent
