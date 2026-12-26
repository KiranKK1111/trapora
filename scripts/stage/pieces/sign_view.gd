class_name SignView
extends PieceView
## A wooden signpost with a few words, not all of them true.

const FONT: Font = preload("res://assets/fonts/Fredoka.ttf")
const BOARD_HEIGHT: float = 62.0
const FONT_SIZE: int = 25
const TEXTS: Dictionary[StringName, String] = {
	&"free_hugs": "FREE HUGS", &"told_you": "NO REFUNDS", &"no_jumping": "PIT? EASY!", &"bless_you": "HAS A COLD",
	&"clean_floor": "CLEAN FLOOR", &"cleaner_floor": "STILL CLEAN", &"ssh": "SHH! ASLEEP", &"lazy": "LAST BUS",
	&"sunny": "SUNNY TODAY", &"mostly_sunny": "MOSTLY SUNNY", &"safe": "100% SAFE", &"really_safe": "SAFE NOW",
	&"jump": "JUMP HERE!", &"dont_jump": "DON'T JUMP!", &"danger": "DANGER!!!", &"still_nothing": "BIG DANGER!",
	&"exit": "EXIT, REALLY", &"exit_maybe": "EXIT, MAYBE", &"this_side_up": "THIS SIDE UP", &"other_side_up": "NOW IN 3D",
	&"small_print": "small print", &"save_power": "SAVE POWER", &"mind_your_head": "HOLD ON TIGHT", &"eat_well": "EAT WELL!",
	&"cute_wheel": "AWW, CUTE!", &"run": "RUN. NOW.", &"small_wheels": "TINY WHEELS", &"jump_again": "SAME AGAIN?", &"long_jump": "TAKE A SEAT",
	&"real_door": "REAL DOOR", &"trust_me": "TRUST ME", &"pick_one": "PICK ONE", &"pick_other": "PICK ANOTHER", &"fast_lane": "FAST LANE",
	&"slow_lane": "SLOW LANE", &"behind_you": "BEHIND YOU!", &"still_behind": "STILL THERE", &"balloons": "NO NEEDLES", &"no_needles": "POP-FREE ZONE",
	&"birthday": "HAPPY BIRTHDAY", &"not_birthday": "NOT TODAY", &"quiet_street": "QUIET STREET", &"music_lesson": "MUSIC LESSON",
	&"dont_move": "DON'T MOVE", &"it_saw_you": "IT SAW YOU", &"going_up": "GOING UP", &"going_down": "GOING DOWN", &"express": "EXPRESS WAY",
	&"return_ticket": "RETURN TICKET", &"dont_slip": "DON'T SLIP", &"do_slip": "DO SLIP!", &"mind_moths": "MOTHS SLEEPING",
	&"sorry_moths": "SORRY, MOTHS", &"just_walk": "JUST WALK", &"mind_the_step": "MIND THE STEP", &"both_ways": "LOOK BOTH WAYS", &"look_left": "LOOK LEFT",
	&"dead_end": "DEAD END", &"other_dead_end": "OTHER END", &"moving_day": "MOVING DAY", &"fragile": "FRAGILE",
	&"patience": "BE PATIENT", &"other_plate": "TRY THE OTHER", &"other_other_plate": "NO, THE OTHER", &"magic_show": "MAGIC SHOW!", &"magic_again": "ENCORE!",
}
## These hang the wrong way round, and can be read once the whole picture has turned over.
const UPSIDE_DOWN: Array[StringName] = [&"this_side_up"]
const INK := Color("4a2a1a")
const WOOD := Color("c98f56")

var _text: String
var _lean: float


func _init(p_model: PieceModel, theme: WorldTheme) -> void:
	super(p_model, theme)
	_text = TEXTS.get(model.spec.variant, "?")
	_lean = 0.05 if roundi(position.x / Playfield.CELL) % 2 == 0 else -0.06


## A sign never moves, so it is drawn only once.
func sync(_delta: float) -> void:
	pass


func _draw() -> void:
	var size: int = 17 if model.spec.variant == &"small_print" else FONT_SIZE
	var width: float = FONT.get_string_size(_text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, size).x + 40.0
	var foot := Vector2(model.rect.size.x * 0.5, model.rect.size.y)
	var outline: Color = FoodPainter.OUTLINE
	draw_line(foot + Vector2(0.0, 2.0), foot + Vector2(0.0, -96.0), outline, 17.0, true)
	draw_line(foot + Vector2(0.0, 2.0), foot + Vector2(0.0, -94.0), WOOD.darkened(0.35), 11.0, true)
	draw_line(foot + Vector2(-3.0, 0.0), foot + Vector2(-3.0, -92.0), WOOD.darkened(0.15), 3.0, true)
	for side: float in [-1.0, 1.0]:
		draw_colored_polygon(PackedVector2Array([foot + Vector2(side * 3.0, 2.0), foot + Vector2(side * 9.0, -17.0), foot + Vector2(side * 17.0, 2.0)]), _theme.cover)
	draw_set_transform(foot + Vector2(0.0, -80.0), _lean, Vector2(1.0, -1.0 if UPSIDE_DOWN.has(model.spec.variant) else 1.0))
	_draw_board(width * 0.5 + 4.0, BOARD_HEIGHT * 0.5 + 4.0, outline, outline)
	_draw_board(width * 0.5, BOARD_HEIGHT * 0.5, WOOD.lightened(0.22), WOOD.darkened(0.12))
	for y: float in [-14.0, 13.0]:
		draw_line(Vector2(-width * 0.5 + 12.0, y), Vector2(width * 0.5 - 12.0, y + 1.5), Color(WOOD.darkened(0.35), 0.4), 2.0, true)
	for x: float in [-width * 0.5 + 9.0, width * 0.5 - 9.0]:
		draw_circle(Vector2(x, 0.0), 3.2, WOOD.darkened(0.55), true, -1.0, true)
	# The outline in the same colour makes the letters bold.
	draw_string_outline(FONT, Vector2(-width * 0.5, size * 0.36), _text, HORIZONTAL_ALIGNMENT_CENTER, width, size, 3, INK)
	draw_string(FONT, Vector2(-width * 0.5, size * 0.36), _text, HORIZONTAL_ALIGNMENT_CENTER, width, size, INK)


## A plank with uneven ends.
func _draw_board(half: float, height: float, light: Color, dark: Color) -> void:
	var board := PackedVector2Array([Vector2(-half, -height + 3.0), Vector2(half - 4.0, -height), Vector2(half, -height * 0.2), Vector2(half - 6.0, height * 0.3),
			Vector2(half - 1.0, height - 2.0), Vector2(-half + 5.0, height), Vector2(-half + 1.0, height * 0.2), Vector2(-half + 7.0, -height * 0.3)])
	draw_polygon(board, OrganicShape.vertical_gradient(board, light, dark, -height, height))
