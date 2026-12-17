extends RefCounted
## Single point of access to Defilade's runtime.
##
## Every game-specific property or method name lives in this file, so an Early
## Access update only ever has to be fixed here. Missing members are reported
## once in the log instead of failing silently.

const PROP_ARENA := &"arena"
const PROP_MAP := &"map"
const PROP_COMMAND := &"command"
const PROP_COVER := &"cover"
const PROP_SUPPLY := &"supply"
const PROP_CAMERA := &"camera"
const PROP_PLAYER_TEAM := &"player_team"
const PROP_SOLDIERS := &"soldiers"
const PROP_SQUADS := &"squads"
const PROP_VEHICLES := &"vehicles"
const PROP_RTS_COMMANDER := &"rts_commander"

var _api: Object
var _reported: Dictionary = {}


func _init(api: Object) -> void:
	_api = api


func game() -> Node:
	return _api.get_game()


## True while a match is running. DefiladeSE's own flag stays false in Early
## Access, the arena is the reliable signal.
func in_match() -> bool:
	return arena() != null


func arena() -> Node3D:
	return _node(PROP_ARENA) as Node3D


func map() -> Node:
	return _node(PROP_MAP)


func command() -> Node3D:
	return _node(PROP_COMMAND) as Node3D


func cover_system() -> Node:
	return _node(PROP_COVER)


func supply_net() -> Node:
	return _node(PROP_SUPPLY)


func camera() -> Camera3D:
	return _node(PROP_CAMERA) as Camera3D


## AI commander of both teams (rts_commander.gd).
func rts_commander() -> Node:
	return _node(PROP_RTS_COMMANDER)


## Environment of the game's WorldEnvironment node, or null.
func world_environment() -> Environment:
	var holders: Array[Node] = _scene_children("WorldEnvironment")
	return (holders[0] as WorldEnvironment).environment if not holders.is_empty() else null


## The game's directional lights (sun and fill light), in scene order.
func directional_lights() -> Array[DirectionalLight3D]:
	var lights: Array[DirectionalLight3D] = []
	for node: Node in _scene_children("DirectionalLight3D"):
		lights.append(node as DirectionalLight3D)
	return lights


func player_team() -> int:
	return int(_get_game_prop(PROP_PLAYER_TEAM, 0))


func soldiers() -> Array:
	return _array(PROP_SOLDIERS)


func squads() -> Array:
	return _array(PROP_SQUADS)


func vehicles() -> Array:
	return _array(PROP_VEHICLES)


## Reads [param property] from a game object, logging once if it is missing.
func read_checked(target: Object, property: StringName, fallback: Variant = null) -> Variant:
	if target == null or not is_instance_valid(target):
		return fallback
	if not property in target:
		_report_once("missing property %s on %s" % [property, _describe(target)])
		return fallback
	return target.get(property)


## Calls a game method after checking that it exists and takes [param args].
## Returns null and logs once if the game no longer matches.
func call_checked(target: Object, method: StringName, args: Array = []) -> Variant:
	if target == null or not is_instance_valid(target):
		return null
	if not target.has_method(method):
		_report_once("missing method %s on %s" % [method, _describe(target)])
		return null
	var arity: Vector2i = _arity(target, method)
	if args.size() < arity.x or args.size() > arity.y:
		_report_once(
			"method %s takes %d..%d args, got %d" % [method, arity.x, arity.y, args.size()]
		)
		return null
	return target.callv(method, args)


## Minimum and maximum argument count, taking default arguments into account.
func _arity(target: Object, method: StringName) -> Vector2i:
	for info: Dictionary in target.get_method_list():
		if info.name == method:
			var total: int = info.args.size()
			return Vector2i(total - info.default_args.size(), total)
	var count: int = target.get_method_argument_count(method)
	return Vector2i(count, count)


func _node(prop: StringName) -> Node:
	var value: Variant = _get_game_prop(prop, null)
	if value is Node and is_instance_valid(value):
		return value
	return null


## Lighting nodes sit directly under the game node, both in the demo and in EA.
func _scene_children(type: String) -> Array[Node]:
	var g: Node = game()
	return g.find_children("*", type, false, false) if g else ([] as Array[Node])


func _array(prop: StringName) -> Array:
	var value: Variant = _get_game_prop(prop, [])
	return value if value is Array else []


func _get_game_prop(prop: StringName, fallback: Variant) -> Variant:
	var g: Node = game()
	if g == null:
		return fallback
	return read_checked(g, prop, fallback)


func _report_once(message: String) -> void:
	if _reported.has(message):
		return
	_reported[message] = true
	_api.log_warn("[game_adapter] " + message)


func _describe(target: Object) -> String:
	var script: Script = target.get_script()
	return script.resource_path.get_file() if script else target.get_class()
