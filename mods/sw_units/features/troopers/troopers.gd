extends RefCounted
## Imperial troopers for BLUFOR infantry. For now it only detects them and logs
## one line per new infantry class, which verifies detection in Early Access
## before any optics are built on top of it.

const TAG := "[troopers] "

var _api: Object
var _units: RefCounted
var _watch: RefCounted
## Infantry class id -> number of soldiers detected this match.
var _counts: Dictionary = {}


func _init(api: Object, core: RefCounted) -> void:
	_api = api
	_units = core.units
	_watch = core.watch_spawns(
		_units.is_soldier, _is_set_up, _on_soldier_ready, core.adapter.soldiers
	)
	api.on("match_ended", _on_match_ended)


func detected_counts() -> Dictionary:
	return _counts


## Soldiers get their class, skeleton and model a moment after spawning.
func _is_set_up(soldier: Object) -> bool:
	return (
		_units.soldier_kind(soldier) != _units.NO_KIND
		and _units.soldier_skeleton(soldier) != null
		and _units.soldier_model(soldier) != null
	)


func _on_soldier_ready(soldier: Object) -> void:
	if not _units.is_blufor(soldier):
		return
	var kind: int = _units.soldier_kind(soldier)
	if not _counts.has(kind):
		_api.log_info(TAG + "first trooper of class %d" % kind)
	_counts[kind] = _counts.get(kind, 0) + 1


func _on_match_ended(_payload: Variant) -> void:
	if not _counts.is_empty():
		_api.log_info(TAG + "troopers per class: %s" % _counts)
	_counts.clear()
