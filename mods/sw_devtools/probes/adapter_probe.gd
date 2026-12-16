extends RefCounted
## Live check of sw_core in a real match.
##
## Logs one adapter snapshot once units have spawned, and places a marker
## through the lifecycle to confirm that match changes are reverted when the
## match ends.

const SNAPSHOT_DELAY_SEC := 20.0
const MARKER_NAME := "SwCoreProbeMarker"
const TAG := "[adapter_probe] "

var _api: Object
var _core: RefCounted
var _timer_host: Node
var _marker: Node3D


func _init(api: Object, core: RefCounted, timer_host: Node) -> void:
	_api = api
	_core = core
	_timer_host = timer_host
	api.on("match_started", _on_match_started)
	api.on("match_ended", _on_match_ended)


func _on_match_started(_payload: Variant) -> void:
	await _timer_host.get_tree().create_timer(SNAPSHOT_DELAY_SEC).timeout
	var adapter: RefCounted = _core.adapter
	if not adapter.in_match():
		_api.log_warn(TAG + "match ended before snapshot")
		return
	_log_snapshot(adapter)
	_marker = Node3D.new()
	_marker.name = MARKER_NAME
	_core.lifecycle.add_node(adapter.arena(), _marker)


func _on_match_ended(_payload: Variant) -> void:
	if _marker == null:
		return
	var reverted: bool = not is_instance_valid(_marker) or _marker.is_queued_for_deletion()
	if reverted:
		_api.log_info(TAG + "lifecycle OK: marker removed on match end")
	else:
		_api.log_warn(TAG + "lifecycle FAILED: marker still present")
	_marker = null


func _log_snapshot(adapter: RefCounted) -> void:
	var nodes: Dictionary = {
		"arena": adapter.arena(),
		"map": adapter.map(),
		"command": adapter.command(),
		"cover": adapter.cover_system(),
		"supply": adapter.supply_net(),
		"camera": adapter.camera(),
	}
	for key: String in nodes:
		var node: Node = nodes[key]
		_api.log_info(TAG + "%s: %s" % [key, _describe(node)])
	var units: Array = [
		adapter.player_team(),
		adapter.soldiers().size(),
		adapter.squads().size(),
		adapter.vehicles().size(),
	]
	_api.log_info(TAG + "team %d, soldiers %d, squads %d, vehicles %d" % units)


func _describe(node: Node) -> String:
	if node == null:
		return "missing"
	var script: Script = node.get_script()
	var source: String = script.resource_path.get_file() if script else node.get_class()
	return "%s (%s)" % [node.name, source]
