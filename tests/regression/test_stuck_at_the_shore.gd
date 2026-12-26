extends GutTest
## A press of jump that came a little too deep was only a stroke, and strokes fade at the surface. Whoever pressed in the
## wrong rhythm never got out of the water.

const TEN_SECONDS: int = 600


func _climbs_out(beat: int, hold: int, start_y: float) -> bool:
	var level: LevelDefinition = LevelFixtures.flat(40)
	level.platforms = [LevelFixtures.platform(&"west", Rect2i(0, 7, 10, 11)), LevelFixtures.platform(&"bed", Rect2i(10, 14, 20, 4)),
		LevelFixtures.platform(&"rock", Rect2i(30, 6, 10, 12))]
	level.waters = [Rect2i(10, 7, 20, 11)]
	var simulation := LevelSimulation.new(level, LevelFixtures.motion())
	simulation.place(Vector2(1700.0, start_y))
	for index: int in TEN_SECONDS:
		simulation.step(PlayerIntent.new(1.0, index % beat == 0, index % beat < hold))
		if simulation.probe.on_floor and not simulation.probe.in_water and simulation.probe.feet.x > 1800.0:
			return true
	return false


func test_every_rhythm_leads_out_when_jump_is_held() -> void:
	for beat: int in range(20, 95, 5):
		for start_y: float in [480.0, 560.0, 700.0, 840.0]:
			assert_true(_climbs_out(beat, ceili(beat * 0.5) + 1, start_y), "every %d steps from %d" % [beat, start_y])


func test_quick_taps_lead_out() -> void:
	for beat: int in [8, 12, 16, 20, 24]:
		for start_y: float in [480.0, 700.0, 840.0]:
			assert_true(_climbs_out(beat, 2, start_y), "every %d steps from %d" % [beat, start_y])


func test_holding_first_and_then_one_press_is_enough() -> void:
	for beat: int in [120, 150]:
		assert_true(_climbs_out(beat, beat - 5, 840.0), "every %d steps" % beat)
