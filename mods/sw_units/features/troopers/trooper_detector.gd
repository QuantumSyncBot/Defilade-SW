extends RefCounted
## Finds BLUFOR soldiers once the game has finished setting them up.
##
## Soldiers enter the tree before their class, skeleton and model exist, so each
## new soldier waits in a queue that is checked a few times per second until it
## is ready or [constant READY_TIMEOUT_SEC] runs out. Every ready BLUFOR soldier
## is reported once through [code]on_detected(soldier, kind)[/code].

const CHECK_INTERVAL_SEC := 0.25
const READY_TIMEOUT_SEC := 6.0
const TAG := "[trooper_detector] "

var _api: Object
var _adapter: RefCounted
var _units: RefCounted
var _on_detected: Callable
## Instance id -> seconds left to become ready.
var _pending: Dictionary = {}
var _done: Dictionary = {}
var _elapsed: float = 0.0
var _timeouts_reported: bool = false


func _init(api: Object, adapter: RefCounted, units: RefCounted, on_detected: Callable) -> void:
	_api = api
	_adapter = adapter
	_units = units
	_on_detected = on_detected
	api.on("node_added", _on_node_added)
	api.on("match_started", _on_match_started)
	api.on("match_ended", _on_match_ended)
	api.on("tick", _on_tick)


## Queues every soldier already in the match, for a mod enabled mid-match.
func scan() -> void:
	for soldier: Object in _adapter.soldiers():
		_queue(soldier)


func pending_count() -> int:
	return _pending.size()


func _on_node_added(node: Node) -> void:
	if _units.is_soldier(node):
		_queue(node)


func _on_match_started(_payload: Variant) -> void:
	scan()


func _on_match_ended(_payload: Variant) -> void:
	_pending.clear()
	_done.clear()


func _on_tick(delta: float) -> void:
	_elapsed += delta
	if _elapsed < CHECK_INTERVAL_SEC or _pending.is_empty():
		return
	for id: int in _pending.keys():
		var soldier: Object = instance_from_id(id)
		if not is_instance_valid(soldier) or _try_detect(soldier):
			_pending.erase(id)
			continue
		_pending[id] -= _elapsed
		if _pending[id] <= 0.0:
			_pending.erase(id)
			_report_timeout(soldier)
	_elapsed = 0.0


func _queue(soldier: Object) -> void:
	var id: int = soldier.get_instance_id()
	if not _done.has(id):
		_pending[id] = READY_TIMEOUT_SEC


## True once the soldier is settled, whether it was reported or belongs to OPFOR.
func _try_detect(soldier: Object) -> bool:
	var kind: int = _units.soldier_kind(soldier)
	if kind == _units.NO_KIND or not _units.soldier_skeleton(soldier):
		return false
	if not _units.soldier_model(soldier):
		return false
	_done[soldier.get_instance_id()] = true
	if _units.is_blufor(soldier):
		_on_detected.call(soldier, kind)
	return true


func _report_timeout(soldier: Object) -> void:
	if _timeouts_reported:
		return
	_timeouts_reported = true
	_api.log_warn(TAG + "soldier never became ready: %s" % soldier)
