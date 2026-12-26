class_name LifecycleMonitor
extends Node
## Turns Android application events into signals.

signal interrupted
signal back_pressed

## Android may report one back press twice, through its old and its new back handling.
const BACK_REPEAT_MSEC: int = 250

var _last_back_msec: int = -BACK_REPEAT_MSEC


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT:
			interrupted.emit()
		NOTIFICATION_WM_GO_BACK_REQUEST:
			_report_back()


## Escape stands in for the back gesture on a development machine.
func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		_report_back()


func _report_back() -> void:
	var now: int = Time.get_ticks_msec()
	if now - _last_back_msec >= BACK_REPEAT_MSEC:
		_last_back_msec = now
		back_pressed.emit()
