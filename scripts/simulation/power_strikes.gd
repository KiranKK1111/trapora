class_name PowerStrikes
extends RefCounted
## What a strong player does to creatures from a distance: thrown sparks and thunder at landing.

const SPARK_REACH: float = 460.0
const SPARK_SPEED: float = 900.0
const SPARK_SIZE: float = 15.0
const SPARK_LIFE: float = 0.75
const SPARK_PAUSE: float = 0.55
const HAND := Vector2(16.0, -34.0)
const THUNDER_REACH: float = 250.0
const THUNDER_HEIGHT: float = 130.0
## Only a real jump makes thunder, not a step down.
const THUNDER_SPEED: float = 380.0

class Spark:
	extends RefCounted
	var position: Vector2
	var velocity: Vector2
	var target: FoeModel
	var life: float = SPARK_LIFE

var sparks: Array[Spark] = []
## What happened in this step.
var has_thrown: bool = false
var has_thundered: bool = false

var _pause: float = 0.0
var _facing: float = 1.0


func reset() -> void:
	sparks.clear()
	has_thrown = false
	has_thundered = false
	_pause = 0.0
	_facing = 1.0


func step(perks: PlayerPerks, player: PlayerProbe, landing_speed: float, pieces: PieceGroup, delta: float) -> void:
	has_thrown = false
	has_thundered = false
	_fly(delta)
	if absf(player.velocity.x) > 20.0:
		_facing = signf(player.velocity.x)
	_pause = maxf(_pause - delta, 0.0)
	if perks.has(PlayerPerks.Power.SPARKS) and _pause == 0.0:
		_throw(player, pieces)
	if perks.has(PlayerPerks.Power.THUNDER) and landing_speed > THUNDER_SPEED:
		_thunder(player, pieces)


func _throw(player: PlayerProbe, pieces: PieceGroup) -> void:
	var from: Vector2 = player.feet + Vector2(HAND.x * _facing, HAND.y)
	var nearest: FoeModel
	var distance: float = SPARK_REACH
	for model: PieceModel in pieces.models:
		var foe: FoeModel = model as FoeModel
		if foe == null or not foe.is_present or not foe.is_target() or _is_chased(foe):
			continue
		var way: Vector2 = foe.rect.get_center() - from
		if way.x * _facing > 0.0 and way.length() < distance and absf(way.y) < distance * 0.6:
			nearest = foe
			distance = way.length()
	if nearest == null:
		return
	var spark := Spark.new()
	spark.position = from
	spark.target = nearest
	spark.velocity = (nearest.rect.get_center() - from).normalized() * SPARK_SPEED
	sparks.append(spark)
	_pause = SPARK_PAUSE
	has_thrown = true


func _is_chased(foe: FoeModel) -> bool:
	return sparks.any(func(spark: Spark) -> bool: return spark.target == foe)


func _fly(delta: float) -> void:
	for index: int in range(sparks.size() - 1, -1, -1):
		var spark: Spark = sparks[index]
		spark.life -= delta
		if spark.target.is_target():
			spark.velocity = (spark.target.rect.get_center() - spark.position).normalized() * SPARK_SPEED
		spark.position += spark.velocity * delta
		var is_hit: bool = spark.target.is_target() and spark.target.rect.grow(SPARK_SIZE).has_point(spark.position)
		if is_hit:
			spark.target.defeat()
		if is_hit or spark.life <= 0.0:
			sparks.remove_at(index)


func _thunder(player: PlayerProbe, pieces: PieceGroup) -> void:
	has_thundered = true
	var area := Rect2(player.feet.x - THUNDER_REACH, player.feet.y - THUNDER_HEIGHT, THUNDER_REACH * 2.0, THUNDER_HEIGHT + 20.0)
	for model: PieceModel in pieces.models:
		var foe: FoeModel = model as FoeModel
		if foe != null and foe.is_present and foe.is_target() and foe.rect.intersects(area):
			foe.defeat()
