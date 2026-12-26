class_name ReplayInput
extends PlayerInputSource
## Plays back prepared input, one entry per step.

var intents: Array[PlayerIntent] = []
var _next: int = 0


func start(route: Route) -> void:
	intents = route.get_intents()
	_next = 0


func poll() -> PlayerIntent:
	_next += 1
	return intents[_next - 1] if _next <= intents.size() else PlayerIntent.new()
