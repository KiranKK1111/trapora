class_name LevelIssue
extends RefCounted
## One reason a level cannot be played.

var code: StringName
var detail: String


func _init(p_code: StringName, p_detail: String) -> void:
	code = p_code
	detail = p_detail


func _to_string() -> String:
	return "%s: %s" % [code, detail]
