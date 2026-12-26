class_name Hud
extends CanvasLayer
## In-game display. Shows what it is told and reports button presses.

signal pause_requested
signal resume_requested
signal restart_requested
signal menu_requested
signal settings_requested
## The player does not want to wait for the next level.
signal skip_requested

const CARD_TIME: float = 0.3
const TITLE_STAY: float = 1.6
const BANNER_STAY: float = 1.7
const COUNT_TIME: float = 1.1
const SCORE_DROP: float = 640.0

@onready var touch_controls: TouchControls = %TouchControls
@onready var power_meter: PowerMeter = %PowerMeter
@onready var _level_label: Label = %LevelLabel
@onready var _title_label: Label = %LevelTitle
@onready var _deaths_label: Label = %DeathsLabel
@onready var _score_label: Label = %ScoreLabel
@onready var _banner: Control = %Banner
@onready var _world_label: Label = %WorldName
@onready var _banner_line: Label = %BannerLine
@onready var _result_score: Label = %ResultScore
@onready var _stars: StarRow = %Stars
@onready var _glimmer_label: Label = %GlimmerLabel
@onready var _lap_bar: LapBar = %LapBar
@onready var _error_label: Label = %ErrorLabel
@onready var _pause_button: Button = %PauseButton
@onready var _pause_overlay: Control = %PauseOverlay
@onready var _result_card: Control = %ResultCard
@onready var _reward_label: Label = %ResultReward
@onready var _next_label: Label = %NextLabel
@onready var _next_bar: ProgressBar = %NextBar
@onready var _skip_area: Control = %SkipArea
@onready var _result_time: Label = %ResultTime
@onready var _result_deaths: Label = %ResultDeaths
@onready var _result_glimmers: Label = %ResultGlimmers
@onready var _top_bar: MarginContainer = %TopBar

var _title_tween: Tween
var _banner_tween: Tween
var _score_tween: Tween
var _drop_tween: Tween
var _next_tween: Tween


func _ready() -> void:
	_pause_button.pressed.connect(pause_requested.emit)
	(%ResumeButton as Button).pressed.connect(resume_requested.emit)
	(%RestartButton as Button).pressed.connect(restart_requested.emit)
	(%MenuButton as Button).pressed.connect(menu_requested.emit)
	(%SettingsButton as Button).pressed.connect(settings_requested.emit)
	(%SkipArea as Control).gui_input.connect(_on_result_touched)
	get_viewport().size_changed.connect(_apply_safe_area)
	_apply_safe_area()


## [param command] tells what is special about the mission, if anything.
func show_level(number: int, title: String, laps: int, world: String, command: String = "") -> void:
	show()
	_error_label.hide()
	hide_result()
	_level_label.text = "Mission %d" % number
	_lap_bar.set_laps(laps)
	if command.is_empty():
		_show_banner(world, "Mission %d: %s" % [number, title])
	else:
		_show_banner(title, "Mission %d: %s" % [number, command])


## Names the world the player was pulled into, and what to do there.
func show_rift(world: String, order: String) -> void:
	_show_banner(world, order)


## Shows a short message below the top bar.
func announce(text: String) -> void:
	_show_message(text)


## Shows the lap the player is in, counted from 0.
func show_lap(lap: int, is_new: bool) -> void:
	_lap_bar.set_lap(lap)
	if is_new:
		_show_message("Lap %d" % (lap + 1))


func show_score(score: int) -> void:
	_score_label.text = str(score)
	_score_label.pivot_offset = _score_label.size * Vector2(1.0, 0.5)
	_score_label.scale = Vector2.ONE * 1.18
	if _score_tween != null:
		_score_tween.kill()
	_score_tween = create_tween()
	_score_tween.tween_property(_score_label, ^"scale", Vector2.ONE, 0.2)


## The score loses its hold, bounces around and climbs back as if nothing had happened.
func drop_score() -> void:
	if _drop_tween != null:
		return
	var home: Vector2 = _score_label.position
	_score_label.pivot_offset = _score_label.size * Vector2(1.0, 0.5)
	_drop_tween = create_tween()
	_drop_tween.tween_property(_score_label, ^"rotation", -0.5, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_drop_tween.tween_property(_score_label, ^"position", home + Vector2(-90.0, SCORE_DROP), 0.95).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	_drop_tween.parallel().tween_property(_score_label, ^"rotation", TAU + 0.12, 0.95).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_drop_tween.tween_interval(0.7)
	for hop: int in 4:
		var share: float = 1.0 - (hop + 1) / 4.0
		_drop_tween.tween_property(_score_label, ^"position", home + Vector2(-90.0, SCORE_DROP) * share, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_drop_tween.tween_interval(0.07)
	_drop_tween.tween_property(_score_label, ^"rotation", TAU, 0.15)
	_drop_tween.tween_callback(func() -> void:
		_score_label.rotation = 0.0
		_drop_tween = null)


func show_glimmers(collected: int, total: int) -> void:
	_glimmer_label.text = "%d/%d" % [collected, total]


func show_deaths(deaths: int) -> void:
	_deaths_label.text = str(deaths)


## Something was won for good. It is shown with the result.
func show_reward(text: String) -> void:
	_reward_label.text = text
	_reward_label.visible = not text.is_empty()


func show_result(time: float, deaths: int, collected: int, total: int, score: int, stars: int, next_level: int, wait: float) -> void:
	touch_controls.hide()
	_pause_button.hide()
	_result_time.text = _format_time(time)
	_result_deaths.text = str(deaths)
	_result_glimmers.text = "%d/%d" % [collected, total]
	_stars.show_stars(stars)
	create_tween().tween_method(func(shown: int) -> void: _result_score.text = str(shown), 0, score, COUNT_TIME) \
			.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	# The next level comes by itself. A touch only makes it come sooner.
	_next_label.text = "Next: Mission %d" % next_level
	_next_bar.value = 0.0
	if _next_tween != null:
		_next_tween.kill()
	_next_tween = create_tween()
	_next_tween.tween_property(_next_bar, ^"value", 1.0, wait)
	_skip_area.show()
	_result_card.show()
	_result_card.pivot_offset = _result_card.size * 0.5
	_result_card.scale = Vector2(0.7, 0.7)
	_result_card.modulate.a = 0.0
	var tween: Tween = create_tween().set_parallel()
	tween.tween_property(_result_card, ^"scale", Vector2.ONE, CARD_TIME).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(_result_card, ^"modulate:a", 1.0, CARD_TIME * 0.5)


func hide_result() -> void:
	_result_card.hide()
	_skip_area.hide()
	touch_controls.release_all()
	touch_controls.show()
	_pause_button.show()


func _on_result_touched(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if click != null and click.pressed:
		skip_requested.emit()


func show_error(message: String) -> void:
	show()
	_error_label.text = message
	_error_label.show()


func show_paused(paused: bool) -> void:
	touch_controls.release_all()
	_pause_overlay.visible = paused
	_pause_button.visible = not paused and not _result_card.visible


func _show_message(text: String) -> void:
	_title_label.text = text
	_title_label.modulate.a = 1.0
	if _title_tween != null:
		_title_tween.kill()
	_title_tween = create_tween()
	_title_tween.tween_property(_title_label, ^"modulate:a", 0.0, 0.5).set_delay(TITLE_STAY)


## Names the world and the level in large letters.
func _show_banner(world: String, title: String) -> void:
	_world_label.text = world
	_banner_line.text = title
	_banner.show()
	_banner.modulate.a = 0.0
	if _banner_tween != null:
		_banner_tween.kill()
	_banner_tween = create_tween()
	_banner_tween.tween_property(_banner, ^"modulate:a", 1.0, 0.35).set_delay(0.15)
	_banner_tween.tween_property(_banner, ^"modulate:a", 0.0, 0.5).set_delay(BANNER_STAY)
	_banner_tween.tween_callback(_banner.hide)


func _format_time(seconds: float) -> String:
	var whole: int = floori(seconds)
	@warning_ignore("integer_division")
	return "%d:%02d" % [whole / 60, whole % 60]


func _apply_safe_area() -> void:
	var visible_area: Rect2 = get_viewport().get_visible_rect()
	var safe: Rect2 = SafeArea.of(get_viewport())
	_top_bar.offset_left = safe.position.x
	_top_bar.offset_top = safe.position.y
	_top_bar.offset_right = safe.end.x - visible_area.end.x
