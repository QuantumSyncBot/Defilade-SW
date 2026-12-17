extends RefCounted
## Reads individual units (soldiers and vehicles). Like the game adapter, it is
## the only place that knows the game's unit field names; it reads them through
## the adapter so missing fields are reported the same way.

const PROP_TEAM := &"team"
const PROP_SOLDIER_CLASS := &"cls"
const PROP_KIND := &"kind"
const PROP_SKELETON := &"_skel"
const PROP_MODEL := &"_model"

## Script file of infantry units, matched by name to survive folder moves.
const SOLDIER_SCRIPT := "soldier.gd"
## BLUFOR, the side the mods turn into the Empire.
const BLUFOR_TEAM := 0
const NO_TEAM := -1
const NO_KIND := -1

var _adapter: RefCounted


func _init(adapter: RefCounted) -> void:
	_adapter = adapter


func is_soldier(node: Object) -> bool:
	var script: Script = node.get_script() if node else null
	return script != null and script.resource_path.get_file() == SOLDIER_SCRIPT


func team_of(unit: Object) -> int:
	return int(_adapter.read_checked(unit, PROP_TEAM, NO_TEAM))


func is_blufor(unit: Object) -> bool:
	return team_of(unit) == BLUFOR_TEAM


## Infantry class id (rifleman, MG, marksman ...), or [constant NO_KIND] while
## the soldier is still being set up.
func soldier_kind(soldier: Object) -> int:
	var soldier_class: Variant = _adapter.read_checked(soldier, PROP_SOLDIER_CLASS)
	if not soldier_class is Object:
		return NO_KIND
	return int(_adapter.read_checked(soldier_class, PROP_KIND, NO_KIND))


func soldier_skeleton(soldier: Object) -> Skeleton3D:
	return _adapter.read_checked(soldier, PROP_SKELETON) as Skeleton3D


func soldier_model(soldier: Object) -> Node3D:
	return _adapter.read_checked(soldier, PROP_MODEL) as Node3D
