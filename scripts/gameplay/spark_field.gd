class_name SparkField
extends Node2D
## Draws the sparks a powerful player throws.

const TAIL: float = 0.05

var _time: float = 0.0
var _was_empty: bool = true
var _sparks: Array[PowerStrikes.Spark] = []


func show_sparks(sparks: Array[PowerStrikes.Spark], delta: float) -> void:
	_time += delta
	if sparks.is_empty() and _was_empty:
		return
	_was_empty = sparks.is_empty()
	_sparks = sparks
	queue_redraw()


func _draw() -> void:
	var batch := PolygonBatch.new()
	for spark: PowerStrikes.Spark in _sparks:
		var tail: Vector2 = spark.position - spark.velocity * TAIL
		batch.add(OrganicShape.tapered(spark.position, (spark.position + tail) * 0.5, tail, 22.0, 1.0, 5), Color(1.0, 0.55, 0.15, 0.6))
		batch.add(OrganicShape.ellipse(spark.position, Vector2(15.0, 15.0), 0.0, 14), Color(1.0, 0.5, 0.12, 0.55))
		for index: int in 4:
			var direction := Vector2.from_angle(_time * 14.0 + PI * 0.5 * index)
			var side: Vector2 = direction.orthogonal() * 4.0
			batch.add(PackedVector2Array([spark.position + side, spark.position + direction * 19.0, spark.position - side]), Color("ffe27a"))
		batch.add(OrganicShape.ellipse(spark.position, Vector2(7.0, 7.0), 0.0, 12), Color("fffbe0"))
	batch.draw_on(self)
