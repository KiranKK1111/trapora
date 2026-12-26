class_name EffectDefinition
extends Resource
## A short particle burst.

@export var motion: ParticleProcessMaterial
@export var amount: int = 12
@export var lifetime: float = 0.5
@export var color: Color = Color.WHITE
## Adds light to the picture instead of covering it.
@export var glowing: bool = false
