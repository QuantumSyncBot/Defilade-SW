extends Node
## World theme mod. Creates the core and one instance per feature.

const CORE_PATH := "../sw_core/core.gd"
const FEATURES := ["features/hoth_light/hoth_light.gd"]

var _core: RefCounted


func _mod_init(api: Object) -> void:
	_core = api.load_script(CORE_PATH).new(api, self)
	_core.load_features(FEATURES)


func _mod_unload() -> void:
	_core.shutdown()
