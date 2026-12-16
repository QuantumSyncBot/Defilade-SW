extends RefCounted
## Cool winter lighting: bluish ambient light and shadows, light fog, a slightly
## softer sun. Touches only the game's environment and directional lights.
##
## Values come from profile.json. Each group supports three rule types:
## [code]set[/code] (fixed value), [code]at_least[/code] and [code]at_most[/code]
## (clamp the game's own value). Colours are written as [r, g, b] arrays.

const SETTING := "hoth_light_on"
const SETTING_SPEC := {
	"type": "bool",
	"label": "Hoth lighting",
	"description": "Cool winter lighting with blue shadows and light fog.",
	"default": true,
}
const PROFILE_PATH := "features/hoth_light/profile.json"
## The game may reset its lighting, so the profile is re-applied periodically.
const REAPPLY_INTERVAL_SEC := 2.0
## Lights dimmer than this are effectively off and are ignored.
const MIN_LIGHT_ENERGY := 0.05
## Brightest light gets the "sun" rules, the next one the "fill" rules.
const LIGHT_ROLES := ["sun", "fill"]

var _api: Object
var _adapter: RefCounted
var _lifecycle: RefCounted
var _profile: Dictionary
var _elapsed: float = 0.0


func _init(api: Object, core: RefCounted) -> void:
	_api = api
	_adapter = core.adapter
	_lifecycle = core.create_lifecycle()
	_profile = api.load_json(PROFILE_PATH, {})
	if _profile.is_empty():
		api.log_warn("[hoth_light] profile missing or invalid: " + PROFILE_PATH)
	api.register_setting(SETTING, SETTING_SPEC)
	api.on("tick", _on_tick)
	api.on("setting_changed", _on_setting_changed)


func apply() -> void:
	var environment: Environment = _adapter.world_environment()
	if environment:
		_apply_rules(environment, _profile.get("environment", {}))
	var lights: Array[DirectionalLight3D] = _active_lights()
	for i: int in mini(lights.size(), LIGHT_ROLES.size()):
		_apply_rules(lights[i], _profile.get(LIGHT_ROLES[i], {}))


func _on_tick(delta: float) -> void:
	_elapsed += delta
	if _elapsed < REAPPLY_INTERVAL_SEC:
		return
	_elapsed = 0.0
	if _is_enabled() and _adapter.in_match():
		apply()


func _on_setting_changed(change: Dictionary) -> void:
	if change.get("key") != SETTING:
		return
	if _is_enabled():
		if _adapter.in_match():
			apply()
	else:
		_lifecycle.revert(_lifecycle.Scope.MATCH)


func _is_enabled() -> bool:
	return bool(_api.get_setting(SETTING, true))


func _active_lights() -> Array[DirectionalLight3D]:
	var lights: Array[DirectionalLight3D] = _adapter.directional_lights().filter(
		func(light: DirectionalLight3D) -> bool: return light.light_energy > MIN_LIGHT_ENERGY
	)
	lights.sort_custom(
		func(a: DirectionalLight3D, b: DirectionalLight3D) -> bool:
			return a.light_energy > b.light_energy
	)
	return lights


func _apply_rules(target: Object, rules: Dictionary) -> void:
	for property: String in rules.get("set", {}):
		_set(target, property, _convert(target.get(property), rules.set[property]))
	for property: String in rules.get("at_least", {}):
		_set(target, property, maxf(target.get(property), rules.at_least[property]))
	for property: String in rules.get("at_most", {}):
		_set(target, property, minf(target.get(property), rules.at_most[property]))


func _set(target: Object, property: String, value: Variant) -> void:
	if target.get(property) != value:
		_lifecycle.set_property(target, StringName(property), value)


## JSON has no colour type: arrays become colours where the property is one.
func _convert(current: Variant, value: Variant) -> Variant:
	if current is Color and value is Array:
		return Color(value[0], value[1], value[2])
	return value
