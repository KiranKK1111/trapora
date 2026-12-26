class_name Haptics
extends RefCounted
## Short vibrations. Devices without a vibrator ignore them.

enum Pulse { JUMP, DEATH, VICTORY }

const DURATION_MS: Dictionary[Pulse, int] = { Pulse.JUMP: 12, Pulse.DEATH: 45, Pulse.VICTORY: 30 }
const STRENGTH: Dictionary[Pulse, float] = { Pulse.JUMP: 0.3, Pulse.DEATH: 0.8, Pulse.VICTORY: 0.5 }

var enabled: bool = true


func play(pulse: Pulse) -> void:
	if enabled:
		Input.vibrate_handheld(DURATION_MS[pulse], STRENGTH[pulse])
