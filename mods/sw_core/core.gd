extends RefCounted
## Entry point of the sw_core library.
##
## Every content mod creates its own instance, so each mod reverts only its own
## changes. DefiladeSE compiles scripts from source, which rules out preload and
## class_name; the library therefore loads its parts through the mod's API.
##
## [codeblock]
## const CORE_PATH := "../sw_core/core.gd"
## var _core: RefCounted
##
## func _mod_init(api: Object) -> void:
##     _core = api.load_script(CORE_PATH).new(api)
##
## func _mod_unload() -> void:
##     _core.shutdown()
## [/codeblock]

const LIBRARY_DIR := "../sw_core/"
const EVENT_MATCH_ENDED := "match_ended"

var adapter: RefCounted
## Unit-level reads (team, infantry class, rig), see unit_access.gd.
var units: RefCounted
## Default lifecycle of the owning mod.
var lifecycle: RefCounted

var _lifecycle_script: GDScript
var _lifecycles: Array[RefCounted] = []


func _init(api: Object) -> void:
	adapter = _load_part(api, "game_adapter.gd").new(api)
	units = _load_part(api, "unit_access.gd").new(adapter)
	_lifecycle_script = _load_part(api, "lifecycle.gd")
	lifecycle = create_lifecycle()
	api.on(EVENT_MATCH_ENDED, _on_match_ended)


## Returns a separate lifecycle for one feature, so the feature can be switched
## off on its own. It is still reverted on match end and on shutdown.
func create_lifecycle() -> RefCounted:
	var created: RefCounted = _lifecycle_script.new()
	_lifecycles.append(created)
	return created


## Reverts every change of the owning mod. Call from [code]_mod_unload[/code].
func shutdown() -> void:
	for each: RefCounted in _lifecycles:
		each.revert_all()


func _on_match_ended(_payload: Variant) -> void:
	for each: RefCounted in _lifecycles:
		each.revert(each.Scope.MATCH)


static func _load_part(api: Object, file: String) -> GDScript:
	return api.load_script(LIBRARY_DIR + file)
