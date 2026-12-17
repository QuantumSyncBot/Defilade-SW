extends RefCounted
## Live check of sw_core in a real match.
##
## Logs one adapter snapshot once units have spawned, and places a marker
## through the lifecycle to confirm that match changes are reverted when the
## match ends.

const SNAPSHOT_DELAY_SEC := 20.0
const MARKER_NAME := "SwCoreProbeMarker"
const TAG := "[adapter_probe] "
## Fields the old unit optics relied on; their presence decides the EA design.
const SOLDIER_FIELDS := ["team", "cls", "dead", "_skel", "_model", "_body"]
const VEHICLE_FIELDS := ["team", "kind"]

var _api: Object
var _core: RefCounted
var _marker: Node3D
## Counts match starts, so a snapshot timer from an earlier match can tell it is stale.
var _match_id: int = 0


func _init(api: Object, core: RefCounted) -> void:
	_api = api
	_core = core
	api.on("match_started", _on_match_started)
	api.on("match_ended", _on_match_ended)


func _on_match_started(_payload: Variant) -> void:
	_match_id += 1
	var match_id: int = _match_id
	await _core.host.get_tree().create_timer(SNAPSHOT_DELAY_SEC).timeout
	if match_id != _match_id:
		return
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
	var soldier: Object = _log_fields(adapter.soldiers(), SOLDIER_FIELDS, "soldier")
	_log_fields(adapter.vehicles(), VEHICLE_FIELDS, "vehicle")
	var cls: Variant = soldier.get("cls") if soldier and "cls" in soldier else null
	if cls is Object and "kind" in cls:
		_api.log_info(TAG + "soldier cls.kind=%s" % cls.kind)


## Logs which [param fields] exist on the first unit and returns that unit.
func _log_fields(units: Array, fields: Array, label: String) -> Object:
	var sample: Object = units[0] if not units.is_empty() else null
	if sample == null:
		_api.log_warn(TAG + "no %s to inspect" % label)
		return null
	var found: PackedStringArray = []
	for field: String in fields:
		found.append("%s=%s" % [field, str(sample.get(field)) if field in sample else "MISSING"])
	_api.log_info(TAG + "%s %s: %s" % [label, _describe(sample), ", ".join(found)])
	return sample


func _describe(node: Object) -> String:
	if node == null:
		return "missing"
	var script: Script = node.get_script()
	var source: String = script.resource_path.get_file() if script else node.get_class()
	return "%s (%s)" % [node.get("name"), source]
