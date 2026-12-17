extends RefCounted
## Follows new game objects until the game has finished setting them up, then
## reports each one once.
##
## Units enter the tree before their class, rig or model exist, so every
## candidate waits in a queue that is checked every
## [constant CHECK_INTERVAL_SEC] until [code]is_ready[/code] holds or
## [constant READY_TIMEOUT_SEC] runs out. Create it through
## [code]core.watch_spawns()[/code], which also drives [method check].

const CHECK_INTERVAL_SEC := 0.25
const READY_TIMEOUT_SEC := 6.0
const TAG := "[spawn_watch] "

var _api: Object
var _is_candidate: Callable
var _is_ready: Callable
var _on_ready: Callable
var _existing: Callable
## Instance id -> seconds left to become ready.
var _pending: Dictionary = {}
var _done: Dictionary = {}
var _timeout_reported: bool = false


func _init(
	api: Object, is_candidate: Callable, is_ready: Callable, on_ready: Callable, existing: Callable
) -> void:
	_api = api
	_is_candidate = is_candidate
	_is_ready = is_ready
	_on_ready = on_ready
	_existing = existing
	api.on("node_added", _on_node_added)
	api.on("match_started", _on_match_started)
	api.on("match_ended", _on_match_ended)


## Queues every object already in the match, e.g. for a mod enabled mid-match.
func scan() -> void:
	for node: Object in _existing.call():
		_queue(node)


func pending_count() -> int:
	return _pending.size()


func check(elapsed: float) -> void:
	for id: int in _pending.keys():
		var node: Object = instance_from_id(id)
		if not is_instance_valid(node):
			_pending.erase(id)
		elif _is_ready.call(node):
			_pending.erase(id)
			_done[id] = true
			_on_ready.call(node)
		else:
			_pending[id] -= elapsed
			if _pending[id] <= 0.0:
				_pending.erase(id)
				_report_timeout(node)


func _on_node_added(node: Node) -> void:
	if _is_candidate.call(node):
		_queue(node)


func _on_match_started(_payload: Variant) -> void:
	scan()


func _on_match_ended(_payload: Variant) -> void:
	_pending.clear()
	_done.clear()


func _queue(node: Object) -> void:
	var id: int = node.get_instance_id()
	if not _done.has(id):
		_pending[id] = READY_TIMEOUT_SEC


func _report_timeout(node: Object) -> void:
	if _timeout_reported:
		return
	_timeout_reported = true
	_api.log_warn(TAG + "never became ready: %s" % node)
