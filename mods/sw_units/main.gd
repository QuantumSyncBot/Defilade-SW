extends Node
## Unit mod. Creates the core and one instance per feature.

const CORE_PATH := "../sw_core/core.gd"
const FEATURES := ["features/troopers/troopers.gd"]

var _core: RefCounted
var _features: Array[RefCounted] = []


func _mod_init(api: Object) -> void:
	_core = api.load_script(CORE_PATH).new(api)
	for path: String in FEATURES:
		_features.append(api.load_script(path).new(api, _core))


func _mod_unload() -> void:
	_features.clear()
	_core.shutdown()
