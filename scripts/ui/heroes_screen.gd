class_name HeroesScreen
extends CanvasLayer
## Lets the player choose a hero. They differ only in looks. Some have to be won first, and are only shadows until then.

signal hero_chosen(hero: HeroDefinition)
signal closed

const FADE_TIME: float = 0.18
const POP_TIME: float = 0.25
const TILE := Vector2(180.0, 196.0)
const SHADOW := Color(0.01, 0.012, 0.03, 0.92)

var _heroes: Array[HeroDefinition] = []
var _tiles: Array[Button] = []
var _tween: Tween

@onready var _content: Control = %Content
@onready var _grid: GridContainer = %Grid
@onready var _portrait: HeroPortrait = %Portrait
@onready var _name: Label = %HeroName


func _ready() -> void:
	hide()
	(%ChooseButton as Button).pressed.connect(close)


## Call once with everyone who can be chosen.
func setup(heroes: Array[HeroDefinition]) -> void:
	_heroes = heroes
	var group := ButtonGroup.new()
	for hero: HeroDefinition in heroes:
		var tile := Button.new()
		tile.name = String(hero.id)
		tile.toggle_mode = true
		tile.button_group = group
		tile.focus_mode = Control.FOCUS_NONE
		tile.theme_type_variation = &"HeroTile"
		tile.custom_minimum_size = TILE
		var portrait := HeroPortrait.new()
		portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
		portrait.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 14)
		tile.add_child(portrait)
		portrait.show_hero(hero)
		var lock := Label.new()
		lock.text = "Mission %d" % hero.unlock_mission
		lock.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lock.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		lock.add_theme_font_size_override(&"font_size", 30)
		lock.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 10)
		lock.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lock.hide()
		tile.add_child(lock)
		tile.pressed.connect(_choose.bind(hero))
		_grid.add_child(tile)
		_tiles.append(tile)


## [param record] is the number of missions the player has finished.
func open(current: HeroDefinition, record: int) -> void:
	for index: int in _heroes.size():
		var is_locked: bool = record < _heroes[index].unlock_mission
		_tiles[index].disabled = is_locked
		(_tiles[index].get_child(0) as Control).modulate = SHADOW if is_locked else Color.WHITE
		(_tiles[index].get_child(1) as Control).visible = is_locked
	_show_choice(current)
	show()
	_content.modulate.a = 0.0
	create_tween().tween_property(_content, ^"modulate:a", 1.0, FADE_TIME)


func close() -> void:
	hide()
	closed.emit()


func _choose(hero: HeroDefinition) -> void:
	_show_choice(hero)
	hero_chosen.emit(hero)


func _show_choice(hero: HeroDefinition) -> void:
	_tiles[_heroes.find(hero)].set_pressed_no_signal(true)
	_portrait.show_hero(hero)
	_name.text = hero.title
	_portrait.pivot_offset = _portrait.size * Vector2(0.5, 1.0)
	_portrait.scale = Vector2(0.8, 1.15)
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(_portrait, ^"scale", Vector2.ONE, POP_TIME).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
