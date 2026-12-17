extends RefCounted
## Entry point of the sw_core library.
##
## Every content mod creates its own instance, so each mod reverts only its own
## changes. DefiladeSE compiles scripts from source, which rules out preload and
## class_name; the library therefore loads its parts through the mod's API.
##
## [codeblock]
## const FEATURES := ["features/example/example.gd"]
## var _core: RefCounted
##
## func _mod_init(api: Object) -> void:
##     _core = api.load_script("../sw_core/core.gd").new(api, self)
##     _core.load_features(FEATURES)
##
## func _mod_unload() -> void:
##     _core.shutdown()
## [/codeblock]
##
## A feature is a script whose [code]_init(api, core)[/code] wires itself up
## with the helpers below; it needs no other boilerplate.

const LIBRARY_DIR := "../sw_core/"
## Freed game objects (dead soldiers, wrecks) drop out of the lifecycles this often.
const PRUNE_INTERVAL_SEC := 10.0

var adapter: RefCounted
## Unit-level reads (team, infantry class, rig), see unit_access.gd.
var units: RefCounted
## Default lifecycle of the owning mod.
var lifecycle: RefCounted
## The mod's main node, for timers and nodes that must live in the tree.
var host: Node

var _api: Object
var _lifecycle_script: GDScript
var _spawn_watch_script: GDScript
var _lifecycles: Array[RefCounted] = []
var _features: Array[RefCounted] = []
var _timers: Array[Dictionary] = []
var _switch_defaults: Dictionary = {}


func _init(api: Object, mod_host: Node = null) -> void:
	_api = api
	host = mod_host
	adapter = _load_part("game_adapter.gd").new(api)
	units = _load_part("unit_access.gd").new(adapter)
	_lifecycle_script = _load_part("lifecycle.gd")
	_spawn_watch_script = _load_part("spawn_watch.gd")
	lifecycle = create_lifecycle()
	api.on("tick", _on_tick)
	api.on("match_ended", _on_match_ended)
	every(PRUNE_INTERVAL_SEC, _prune)


## Creates every feature with [code](api, core)[/code] and keeps it alive until
## [method shutdown]. Paths are relative to the mod folder.
func load_features(paths: Array) -> void:
	for path: String in paths:
		var script: GDScript = _api.load_script(path)
		if script == null:
			_api.log_warn("[core] feature failed to compile: " + path)
			continue
		_features.append(script.new(_api, self))


## Returns a separate lifecycle for one feature, so the feature can be switched
## off on its own. It is still reverted on match end and on shutdown.
func create_lifecycle() -> RefCounted:
	var created: RefCounted = _lifecycle_script.new()
	_lifecycles.append(created)
	return created


## Calls [code]callback(elapsed)[/code] every [param interval_sec] of game ticks.
## An interval of 0 runs on every tick.
func every(interval_sec: float, callback: Callable) -> void:
	_timers.append({"interval": interval_sec, "elapsed": 0.0, "callback": callback})


## Registers a bool setting that switches a feature on and off. Switching on
## calls [param apply] during a match; switching off reverts the feature's
## [param feature_lifecycle].
func add_switch(
	key: String, spec: Dictionary, feature_lifecycle: RefCounted, apply: Callable
) -> void:
	_switch_defaults[key] = bool(spec.get("default", true))
	_api.register_setting(key, spec)
	_api.on("setting_changed", _on_switch_changed.bind(key, feature_lifecycle, apply))


func is_on(key: String) -> bool:
	return bool(_api.get_setting(key, _switch_defaults.get(key, true)))


## Follows new game objects until the game has set them up, then reports each
## once; see spawn_watch.gd. [param existing] lists objects already in the match.
func watch_spawns(
	is_candidate: Callable, is_ready: Callable, on_ready: Callable, existing: Callable
) -> RefCounted:
	var watch: RefCounted = _spawn_watch_script.new(
		_api, is_candidate, is_ready, on_ready, existing
	)
	every(watch.CHECK_INTERVAL_SEC, watch.check)
	return watch


## Reverts every change of the owning mod. Call from [code]_mod_unload[/code].
func shutdown() -> void:
	for each: RefCounted in _lifecycles:
		each.revert_all()
	_timers.clear()
	_features.clear()


func _on_tick(delta: float) -> void:
	for timer: Dictionary in _timers:
		timer.elapsed += delta
		var callback: Callable = timer.callback
		if timer.elapsed < timer.interval or not callback.is_valid():
			continue
		var elapsed: float = timer.elapsed
		timer.elapsed = 0.0
		callback.call(elapsed)


func _on_switch_changed(
	change: Dictionary, key: String, feature_lifecycle: RefCounted, apply: Callable
) -> void:
	if change.get("key") != key:
		return
	if not is_on(key):
		feature_lifecycle.revert(feature_lifecycle.Scope.MATCH)
	elif adapter.in_match():
		apply.call()


func _on_match_ended(_payload: Variant) -> void:
	for each: RefCounted in _lifecycles:
		each.revert(each.Scope.MATCH)


func _prune(_elapsed: float) -> void:
	for each: RefCounted in _lifecycles:
		each.prune()


func _load_part(file: String) -> GDScript:
	return _api.load_script(LIBRARY_DIR + file)
