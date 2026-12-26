class_name GenerationReport
extends RefCounted
## What happened while a level was generated.

var level: LevelDefinition
var difficulty: int = 0
var rejected_laps: int = 0
var fallback_laps: int = 0
## Why laps were rejected.
var problems: PackedStringArray = []
## Time the route finder needs to play the level. A person takes longer.
var route_seconds: float = 0.0
var expansions: int = 0
