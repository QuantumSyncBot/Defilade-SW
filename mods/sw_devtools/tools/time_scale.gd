extends RefCounted
## Speeds up a match for watching bot-vs-bot games.
##
## [constant KEY] cycles through [constant STEPS]. The engine time scale is set
## through the lifecycle, so it returns to normal when the match ends. Above 4x
## the AI gets too little thinking time per game second and physics steps get
## coarse, so the steps stop there.

const KEY := KEY_F10
const STEPS: Array[float] = [1.0, 2.0, 4.0]
const TAG := "[time_scale] "

var _api: Object
var _core: RefCounted
var _step: int = 0
var _key_was_down: bool = false


func _init(api: Object, core: RefCounted, _timer_host: Node) -> void:
	_api = api
	_core = core
	api.on("tick", _on_tick)
	api.on("match_ended", _on_match_ended)


func _on_tick(_delta: Variant) -> void:
	var key_down: bool = Input.is_physical_key_pressed(KEY)
	if key_down and not _key_was_down and _core.adapter.in_match():
		cycle()
	_key_was_down = key_down


func cycle() -> void:
	_step = (_step + 1) % STEPS.size()
	_core.lifecycle.set_property(Engine, &"time_scale", STEPS[_step])
	_api.log_info(TAG + "%sx" % STEPS[_step])


func _on_match_ended(_payload: Variant) -> void:
	_step = 0
