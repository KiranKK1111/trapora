class_name AttemptStats
extends RefCounted
## Progress in the level being played. Deaths change neither the lap nor what was collected.

var lap: int = 0
var deaths: int = 0
## Time spent in the level, in seconds.
var time: float = 0.0
## Indexes of the collected glimmers.
var collected: Array[int] = []
var glimmer_total: int = 0
## Power of the player, see [enum PlayerPerks.Power].
var power: int = 0
## Points earned in the level.
var score: int = 0
