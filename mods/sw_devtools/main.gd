extends Node
## Developer tools. Keeps itself thin: creates the core, the probes and the tools.

const CORE_PATH := "../sw_core/core.gd"
const TOOLS := [
	"probes/adapter_probe.gd",
	"tools/time_scale.gd",
]

var _core: RefCounted


func _mod_init(api: Object) -> void:
	_core = api.load_script(CORE_PATH).new(api, self)
	_core.load_features(TOOLS)


func _mod_unload() -> void:
	_core.shutdown()
