extends Node
## Developer tools. Keeps itself thin: creates the core and the probes.

const CORE_PATH := "../sw_core/core.gd"
const PROBES := ["probes/adapter_probe.gd"]

var _core: RefCounted
var _probes: Array[RefCounted] = []


func _mod_init(api: Object) -> void:
	_core = api.load_script(CORE_PATH).new(api)
	for path: String in PROBES:
		_probes.append(api.load_script(path).new(api, _core, self))


func _mod_unload() -> void:
	_probes.clear()
	_core.shutdown()
