extends RefCounted
## Imperial troopers for BLUFOR infantry. For now it only detects them and logs
## one line per new infantry class, which verifies detection in Early Access
## before any optics are built on top of it.

const DETECTOR_PATH := "features/troopers/trooper_detector.gd"
const TAG := "[troopers] "

var _api: Object
var _detector: RefCounted
## Infantry class id -> number of soldiers detected this match.
var _counts: Dictionary = {}


func _init(api: Object, core: RefCounted) -> void:
	_api = api
	_detector = api.load_script(DETECTOR_PATH).new(api, core.adapter, core.units, _on_detected)
	api.on("match_ended", _on_match_ended)


func detected_counts() -> Dictionary:
	return _counts


func _on_detected(_soldier: Object, kind: int) -> void:
	if not _counts.has(kind):
		_api.log_info(TAG + "first trooper of class %d" % kind)
	_counts[kind] = _counts.get(kind, 0) + 1


func _on_match_ended(_payload: Variant) -> void:
	if not _counts.is_empty():
		_api.log_info(TAG + "troopers per class: %s" % _counts)
	_counts.clear()
