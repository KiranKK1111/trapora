class_name TitleScreen
extends CanvasLayer
## The first screen: logo, tagline and play.

signal play_requested
signal settings_requested
signal heroes_requested
signal logo_letter_fell

const FADE_TIME: float = 0.4
## The rest follows once the letters have landed.
const LETTERS_TIME: float = 0.95
const POP_TIME: float = 0.5

@onready var _content: Control = %Content
@onready var _logo: LogoView = %Logo
@onready var _play_button: Button = %PlayButton
@onready var _tagline: Control = %Tagline
@onready var _progress: Control = %Progress
@onready var _progress_label: Label = %ProgressLabel
@onready var _points_label: Label = %PointsLabel
@onready var _stars_label: Label = %StarsLabel


var _time: float = 0.0
var _entrance: Tween


func _ready() -> void:
	_play_button.pressed.connect(_on_play_pressed)
	(%SettingsButton as Button).pressed.connect(settings_requested.emit)
	(%HeroesButton as Button).pressed.connect(heroes_requested.emit)
	_logo.letter_fell.connect(logo_letter_fell.emit)


func open() -> void:
	show()
	_play_button.disabled = false
	_logo.enter()
	_content.modulate.a = 0.0
	if _entrance != null:
		_entrance.kill()
	_entrance = create_tween().set_parallel()
	_entrance.tween_property(_content, ^"modulate:a", 1.0, FADE_TIME)
	for item: Control in [_tagline, _progress]:
		item.modulate.a = 0.0
		_entrance.tween_property(item, ^"modulate:a", 1.0, FADE_TIME).set_delay(LETTERS_TIME)
	_play_button.modulate.a = 0.0
	_entrance.tween_property(_play_button, ^"modulate:a", 1.0, FADE_TIME * 0.5).set_delay(LETTERS_TIME)
	_time = -LETTERS_TIME


## The button bounces in, and then breathes to invite a tap.
func _process(delta: float) -> void:
	if not visible:
		return
	_time += delta
	var share: float = clampf(_time / POP_TIME, 0.0, 1.0)
	var grown: float = Tween.interpolate_value(0.3, 0.7, share, 1.0, Tween.TRANS_BACK, Tween.EASE_OUT)
	_play_button.pivot_offset = _play_button.size * 0.5
	_play_button.scale = Vector2.ONE * (grown + 0.025 * sin(maxf(_time - POP_TIME, 0.0) * 3.4))


## Offers to continue where the player stopped. Laps count from 0.
func show_progress(level: int, lap: int, points: int, stars: int) -> void:
	_play_button.text = "Continue"
	_progress.show()
	_progress_label.text = "Mission %d, lap %d" % [level, lap + 1]
	_points_label.text = str(points)
	_stars_label.text = str(stars)


func hide_progress() -> void:
	_play_button.text = "Play"
	_progress.hide()


func close() -> void:
	_logo.leave()
	hide()


func _on_play_pressed() -> void:
	_play_button.disabled = true
	play_requested.emit()
