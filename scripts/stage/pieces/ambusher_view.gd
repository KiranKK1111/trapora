class_name AmbusherView
extends PieceView
## Thorns that lie in wait. Only small buds show until someone comes near.

const RISE_TIME: float = 0.07
const SINK_TIME: float = 0.25
const BUD: float = 0.16


func _draw() -> void:
	var ambusher: AmbusherModel = model
	var height: float = BUD
	var shake: float = 0.0
	match ambusher.state:
		AmbusherModel.State.STIRRING:
			height = BUD + 0.1 + 0.05 * sin(ambusher.time * 40.0)
			shake = sin(ambusher.time * 55.0) * 2.4
		AmbusherModel.State.UP:
			height = lerpf(0.3, 1.12, minf(ambusher.time / RISE_TIME, 1.0)) - 0.08 * minf(ambusher.time / 0.2, 1.0)
		AmbusherModel.State.RESTING:
			height = lerpf(1.04, BUD, minf(ambusher.time / SINK_TIME, 1.0))
	var width: float = model.rect.size.x
	var batch := PolygonBatch.new()
	var count: int = roundi(width / 21.0)
	for index: int in count:
		var foot := Vector2((index + 0.5) * width / count + shake, AmbusherModel.HEIGHT + 8.0)
		var tall: float = (AmbusherModel.HEIGHT + 8.0) * height * (1.0 - 0.14 * (index % 2))
		var lean: float = sin(index * 2.7 + position.x) * 6.0 * height
		ThornPainter.add(batch, _theme, foot, foot + Vector2(-lean, -tall * 0.55), foot + Vector2(lean, -tall - 6.0), 21.0)
	batch.draw_on(self)
