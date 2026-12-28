extends GutTest
## Evenly spaced pictures on screens that are faster than the device, and the numbers that show it.


func after_each() -> void:
	Engine.max_fps = 0


func test_a_device_that_keeps_up_with_its_screen_is_left_alone() -> void:
	assert_eq(FramePacer.choose_limit(120.0, 118.0), 0)
	assert_eq(FramePacer.choose_limit(60.0, 41.0), 0, "an ordinary screen needs no help")
	assert_eq(FramePacer.choose_limit(90.0, 70.0), 0, "half of 90 would be too few")


func test_a_device_that_cannot_keep_up_draws_every_second_picture() -> void:
	assert_eq(FramePacer.choose_limit(120.0, 84.0), 60)
	assert_eq(FramePacer.choose_limit(144.0, 100.0), 72)


func test_it_decides_only_after_two_slow_windows_in_a_row() -> void:
	var pacer := FramePacer.new()
	add_child_autofree(pacer)
	pacer.refresh = 120.0
	watch_signals(pacer)
	# Three seconds at 80 pictures a second: one slow window.
	for index: int in 241:
		pacer.watch(1.0 / 80.0)
	assert_eq(pacer.limit, 0, "one slow window can be chance")
	# A window that keeps up starts the count again.
	for index: int in 361:
		pacer.watch(1.0 / 120.0)
	for index: int in 241:
		pacer.watch(1.0 / 80.0)
	assert_eq(pacer.limit, 0)
	pacer.watch(0.5)
	for index: int in 241:
		pacer.watch(1.0 / 80.0)
	assert_eq(pacer.limit, 60, "a pause in between does not count")
	assert_eq(Engine.max_fps, 60)
	assert_signal_emitted_with_parameters(pacer, "limited", [60])
	pacer.release()
	assert_eq(Engine.max_fps, 0)
	assert_eq(pacer.limit, 0)


func test_the_numbers_say_what_matters() -> void:
	assert_eq(SpeedMeter.describe(117.6, 0.0214, 120.0, 0, true), "118 pictures/s  ·  longest wait 21 ms  ·  screen 120 Hz  ·  rich")
	assert_eq(SpeedMeter.describe(60.0, 0.017, 120.0, 60, false), "60 pictures/s  ·  longest wait 17 ms  ·  screen 120 Hz  ·  held at 60  ·  plain")


func test_the_wish_to_see_them_is_kept() -> void:
	var settings := GameSettings.new()
	assert_false(settings.show_speed, "nobody is shown numbers without asking")
	settings.show_speed = true
	assert_true(GameSettings.from_dictionary(settings.to_dictionary()).show_speed)
