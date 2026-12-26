class_name JesterModel
extends RulerModel
## The Trickster himself, who thought of all this. He stands in three places at once, and two of them are lies.

enum State { AWAY, ARRIVING, HIDING, SHOWING, HURT, BEATEN }

const SIZE := Vector2(74.0, 104.0)
const PLACES: Array[float] = [0.18, 0.5, 0.82]
const ARRIVE_TIME: float = 1.2
const HIDE_TIME: float = 1.5
const SHOW_TIME: float = 4.2
const CARD := Vector2(46.0, 62.0)
const CARD_AIM: float = 0.6
const CARD_FALL: float = 0.24
const CARD_PAUSES: Array[float] = [1.25, 1.0, 0.82]
## A card thrown while he hides comes sooner.
const HIDE_HASTE: float = 0.55

class Card:
	extends RefCounted
	var x: float
	var age: float

var state: State
## The place where he really is.
var real: int
## Lies that were found out.
var burst: Array[bool] = [false, false, false]
var cards: Array[Card] = []
var _turn: int
var _until_card: float
var _fake_bounce: bool


func reset() -> void:
	_begin()
	state = State.AWAY
	real = 1
	burst = [false, false, false]
	cards.clear()
	_turn = 0
	_until_card = 1.0
	_fake_bounce = false
	rect = get_place(1)


func get_place(index: int) -> Rect2:
	return Rect2(_arena.position.x + _arena.size.x * PLACES[index] - SIZE.x * 0.5, _arena.end.y - SIZE.y, SIZE.x, SIZE.y)


func step(player: PlayerProbe, delta: float) -> void:
	time += delta * (_get_pace() if state == State.HIDING else 1.0)
	_drop_cards(player, delta)
	match state:
		State.AWAY:
			if player.feet.x > _arena.position.x + spec.reach:
				_enter(State.ARRIVING)
				event = &"tease"
		State.ARRIVING:
			if time >= ARRIVE_TIME:
				_enter(State.HIDING)
				event = &"poof"
		State.HIDING:
			if time >= HIDE_TIME:
				_turn += 1
				# It looks like chance, but it is the same for the same steps of the player.
				real = (_turn * _turn * 7 + health * 5 + int(absf(player.feet.x))) % PLACES.size()
				burst = [false, false, false]
				rect = get_place(real)
				_enter(State.SHOWING)
				event = &"swap"
		State.SHOWING:
			if time >= SHOW_TIME:
				_enter(State.HIDING)
				event = &"poof"
		State.HURT:
			if time >= HURT_TIME:
				_enter(State.HIDING)
				event = &"poof"
		State.BEATEN:
			_say_farewell(delta)


func is_open() -> bool:
	return state == State.SHOWING


func is_away() -> bool:
	return state != State.SHOWING


func is_beaten() -> bool:
	return state == State.BEATEN


func copy_state(from: PieceModel) -> void:
	var other: JesterModel = from
	state = other.state
	time = other.time
	health = other.health
	facing = other.facing
	rect = other.rect
	real = other.real
	burst = other.burst.duplicate()
	_turn = other._turn
	_until_card = other._until_card
	_fake_bounce = other._fake_bounce
	cards.clear()
	for card: Card in other.cards:
		var twin := Card.new()
		twin.x = card.x
		twin.age = card.age
		cards.append(twin)


func overlaps(player: Rect2) -> bool:
	return super(player) or _find_fake(player) >= 0 or _is_hit(player)


func touch(player: PlayerProbe) -> Contact:
	_fake_bounce = false
	if _is_hit(player.get_rect()):
		return Contact.KILL
	var fake: int = _find_fake(player.get_rect())
	if fake >= 0:
		if player.velocity.y <= 0.0 or player.feet.y > rect.position.y + STOMP_DEPTH:
			return Contact.NONE
		burst[fake] = true
		_fake_bounce = true
		event = &"tease"
		return Contact.BOUNCE
	return super(player) if is_open() and rect.intersects(player.get_rect()) else Contact.NONE


func get_kick() -> float:
	return 0.0 if _fake_bounce else super()


func get_state_key() -> int:
	return ((health * 10 + state) * 100 + int(time * 8.0)) * 1000 + (int(cards[0].x / 40.0) if not cards.is_empty() else 0) * 4 + real


## Where a card is, from above the screen down to the ground.
func get_card_area(card: Card) -> Rect2:
	var share: float = clampf((card.age - CARD_AIM) / CARD_FALL, 0.0, 1.0)
	return Rect2(Vector2(card.x - CARD.x * 0.5, lerpf(-CARD.y * 1.5, _arena.end.y - CARD.y, share)), CARD)


func _is_hit(player: Rect2) -> bool:
	for card: Card in cards:
		if card.age > CARD_AIM and get_card_area(card).grow(-6.0).intersects(player):
			return true
	return false


func _find_fake(player: Rect2) -> int:
	if state == State.SHOWING:
		for index: int in PLACES.size():
			if index != real and not burst[index] and get_place(index).intersects(player):
				return index
	return -1


func _drop_cards(player: PlayerProbe, delta: float) -> void:
	for index: int in range(cards.size() - 1, -1, -1):
		cards[index].age += delta
		if cards[index].age > CARD_AIM + CARD_FALL + 0.1:
			cards.remove_at(index)
	if state != State.SHOWING and state != State.HIDING:
		return
	_until_card -= delta
	if _until_card <= 0.0:
		_until_card = CARD_PAUSES[MAX_HEALTH - health] * (HIDE_HASTE if state == State.HIDING else 1.0)
		var card := Card.new()
		card.x = player.feet.x
		cards.append(card)


func _suffer() -> void:
	cards.clear()
	_enter(State.BEATEN if health == 0 else State.HURT)


func _enter(next: State) -> void:
	state = next
	time = 0.0
