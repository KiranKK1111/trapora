extends GutTest
## Bug found 2026-12-23 on Android 16: one back press is delivered twice within a few milliseconds, so the game
## paused and resumed at once.


func test_two_notifications_in_a_row_are_one_press() -> void:
	var lifecycle := LifecycleMonitor.new()
	add_child_autofree(lifecycle)
	watch_signals(lifecycle)
	lifecycle.notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	lifecycle.notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	assert_signal_emit_count(lifecycle, "back_pressed", 1)
	OS.delay_msec(LifecycleMonitor.BACK_REPEAT_MSEC + 20)
	lifecycle.notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	assert_signal_emit_count(lifecycle, "back_pressed", 2)
