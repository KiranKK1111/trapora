class_name SettingsScreen
extends CanvasLayer
## Lets the player change the [GameSettings]. Every change applies at once.

signal changed
signal closed
signal reset_requested

const FADE_TIME: float = 0.18
const RESET_TEXT: String = "Start over"
const RESET_QUESTION: String = "Erase everything?"

var _settings := GameSettings.new()
var _is_loading: bool = false
var _is_reset_armed: bool = false

@onready var _content: Control = %Content
@onready var _music: Slider = %MusicSlider
@onready var _sound: Slider = %SoundSlider
@onready var _size: Slider = %SizeSlider
@onready var _opacity: Slider = %OpacitySlider
@onready var _vibration: ToggleSwitch = %VibrationSwitch
@onready var _shake: ToggleSwitch = %ShakeSwitch
@onready var _rich: ToggleSwitch = %RichSwitch
@onready var _speed: ToggleSwitch = %SpeedSwitch
@onready var _stick: ToggleSwitch = %StickSwitch
@onready var _left: ToggleSwitch = %LeftSwitch
@onready var _reset: Button = %ResetButton
@onready var _preview: ControlPreview = %ControlPreview


func _ready() -> void:
	hide()
	for slider: Slider in [_music, _sound, _size, _opacity]:
		slider.value_changed.connect(func(_value: float) -> void: _store())
	_rich.toggled.connect(func(_pressed: bool) -> void:
		if not _is_loading:
			_settings.is_graphics_decided = true)
	for toggle: ToggleSwitch in [_vibration, _shake, _rich, _speed, _stick, _left]:
		toggle.toggled.connect(func(_pressed: bool) -> void: _store())
	(%DoneButton as Button).pressed.connect(close)
	_reset.pressed.connect(_on_reset_pressed)


## Starting over is only offered outside a level.
func open(settings: GameSettings, can_reset: bool) -> void:
	_settings = settings
	_is_loading = true
	_music.value = settings.music_level
	_sound.value = settings.sound_level
	_size.value = settings.button_size
	_opacity.value = settings.button_opacity
	_vibration.button_pressed = settings.vibration
	_shake.button_pressed = settings.screen_shake
	_rich.button_pressed = settings.rich_graphics
	_speed.button_pressed = settings.show_speed
	_stick.button_pressed = settings.use_stick
	_left.button_pressed = settings.left_handed
	_is_loading = false
	_is_reset_armed = false
	_reset.text = RESET_TEXT
	_reset.visible = can_reset
	show()
	_content.modulate.a = 0.0
	create_tween().tween_property(_content, ^"modulate:a", 1.0, FADE_TIME)


func close() -> void:
	if visible:
		hide()
		closed.emit()


func show_controls(configuration: ControlConfiguration) -> void:
	_preview.show_configuration(configuration)


func _store() -> void:
	if _is_loading:
		return
	_settings.music_level = roundi(_music.value)
	_settings.sound_level = roundi(_sound.value)
	_settings.button_size = roundi(_size.value)
	_settings.button_opacity = roundi(_opacity.value)
	_settings.vibration = _vibration.button_pressed
	_settings.screen_shake = _shake.button_pressed
	_settings.rich_graphics = _rich.button_pressed
	_settings.show_speed = _speed.button_pressed
	_settings.use_stick = _stick.button_pressed
	_settings.left_handed = _left.button_pressed
	changed.emit()


## The first press only asks, so that nobody loses progress by accident.
func _on_reset_pressed() -> void:
	if _is_reset_armed:
		reset_requested.emit()
		close()
	else:
		_is_reset_armed = true
		_reset.text = RESET_QUESTION
