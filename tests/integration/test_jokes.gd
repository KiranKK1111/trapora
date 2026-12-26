extends GutTest
## Pranks and remarks: they happen on the screen only, and they always end.

const SAVE_PATH: String = "user://test_jokes.json"
const MAIN: PackedScene = preload("res://scenes/bootstrap/main.tscn")
const SEQUENCE: LevelSequence = preload("res://tests/fixtures/levels/practice_sequence.tres")

var _main: Main
var _session: GameplaySession
var _player: PlayerController
var _screen: PrankScreen
var _bubbles: SpeechBubbles


func before_each() -> void:
	SaveStore.new(SAVE_PATH).delete()
	_main = MAIN.instantiate()
	_main.save_store = SaveStore.new(SAVE_PATH)
	_main.level_source = HandcraftedLevelSource.new(SEQUENCE)
	add_child_autofree(_main)
	_session = _main.get_node("Gameplay")
	_player = _session.get_node("Player")
	_screen = _session.get_node("PrankScreen")
	_bubbles = _session.get_node("SpeechBubbles")
	await wait_physics_frames(3)
	(_main.get_node("TitleScreen") as TitleScreen).close()
	_session.start_level(1)


func after_each() -> void:
	get_tree().paused = false
	SaveStore.new(SAVE_PATH).delete()


func _happen(event: StringName) -> void:
	_session.piece_event.emit(event, _player.position)


func test_pranks_end_when_the_place_is_left() -> void:
	assert_false(_screen.is_busy(), "an unused screen costs nothing")
	for prank: StringName in [&"prank_flip", &"prank_dark"]:
		_happen(prank)
		await wait_physics_frames(4)
		assert_true(_screen.is_busy(), prank)
		_happen(PrankModel.OVER)
		await wait_seconds(0.5)
		assert_false(_screen.is_busy(), prank)
	for prank: StringName in [&"prank_tiny", &"prank_giant"]:
		_happen(prank)
		assert_ne(_player.joke_size, 1.0)
		_happen(PrankModel.OVER)
		assert_eq(_player.joke_size, 1.0)


func test_a_death_ends_every_prank_at_once() -> void:
	_happen(&"prank_flip")
	_happen(&"prank_card")
	_happen(&"prank_giant")
	await wait_physics_frames(5)
	_player.die(&"fall")
	assert_false(_screen.is_busy())
	assert_false(_screen.is_turned())
	assert_eq(_player.joke_size, 1.0)


func test_false_victory_disappears_by_itself() -> void:
	_happen(&"prank_card")
	await wait_physics_frames(3)
	assert_true(_screen.is_busy())
	assert_eq(_session.phase, GameplaySession.Phase.PLAYING, "the game goes on")
	await wait_seconds(PrankScreen.CARD_TIME + PrankScreen.CARD_STAY + 0.6)
	assert_false(_screen.is_busy())


func test_score_returns_to_its_place() -> void:
	var label: Label = _main.get_node("Hud").find_child("ScoreLabel")
	await wait_physics_frames(3)
	var home: Vector2 = label.position
	_happen(&"prank_score")
	await wait_seconds(0.9)
	assert_gt(label.position.y, home.y + 100.0)
	await wait_seconds(3.0)
	assert_almost_eq(label.position, home, Vector2.ONE)
	assert_eq(label.rotation, 0.0)


func test_display_stays_above_the_pranks() -> void:
	assert_gt((_main.get_node("Hud") as CanvasLayer).layer, _screen.layer, "buttons and score never turn over")


func test_remarks_fade_and_do_not_interrupt_each_other() -> void:
	_happen(&"punch")
	var first: String = _bubbles.get_text(0)
	assert_has(BanterLines.LINES[&"punch"], first)
	_happen(&"boo")
	assert_eq(_bubbles.get_text(0), first)
	await wait_seconds(SpeechBubbles.STAY + 0.5)
	assert_eq(_bubbles.get_text(0), "")


func test_every_line_is_short_and_every_failure_has_some() -> void:
	for event: StringName in BanterLines.LINES:
		for line: String in BanterLines.get_lines(event):
			assert_lt(line.length(), 22, line)
	for cause: StringName in [LevelSimulation.CAUSE_FALL, LevelSimulation.CAUSE_THORNS, LevelSimulation.CAUSE_PIECE]:
		for deaths: int in 6:
			for line: String in BanterLines.get_farewell(cause, deaths):
				assert_lt(line.length(), 34, line)


func test_every_new_event_is_heard() -> void:
	var feedback: GameplayFeedback = _session.get_node("Feedback")
	for event: StringName in [&"punch", &"inhale", &"sneeze", &"slip", &"wake", &"snore", &"giant_step", &"grumble", &"crackle", &"zap", &"rainbow", &"boo",
			&"prank_card", &"prank_flip", &"prank_dark", &"prank_tiny", &"prank_giant", &"prank_score"]:
		assert_has(feedback.piece_sounds, event)


func test_only_a_kicked_hero_tumbles() -> void:
	watch_signals(_player)
	_player.velocity = Vector2(420.0, 0.0)
	(_session.get_node("JokeDirector") as JokeDirector)._process(0.0)
	assert_signal_not_emitted(_player, "tumbled")
	_player.velocity = Vector2(PuncherModel.KICK, 0.0)
	for index: int in 3:
		(_session.get_node("JokeDirector") as JokeDirector)._process(0.0)
	assert_signal_emit_count(_player, "tumbled", 1)
