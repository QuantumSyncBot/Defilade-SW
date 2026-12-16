extends "res://tests/test_case.gd"

const FakeApi := preload("res://tests/fakes/fake_api.gd")
const FakeGame := preload("res://tests/fakes/fake_game.gd")

var _api: RefCounted
var _core: RefCounted
var _environment: Environment
var _sun: DirectionalLight3D
var _fill: DirectionalLight3D


func _setup() -> RefCounted:
	_api = FakeApi.new()
	_api.mod_dir = "res://mods/sw_world/"
	_api.game = FakeGame.new()
	_api.game.arena = Node3D.new()
	var holder := WorldEnvironment.new()
	_environment = Environment.new()
	_environment.ambient_light_energy = 0.1
	holder.environment = _environment
	_api.game.add_child(holder)
	_fill = _light(0.6)
	_sun = _light(3.0)
	_light(0.0)
	_core = _api.load_script("../sw_core/core.gd").new(_api)
	return _api.load_script("features/hoth_light/hoth_light.gd").new(_api, _core)


func _light(energy: float) -> DirectionalLight3D:
	var light := DirectionalLight3D.new()
	light.light_energy = energy
	_api.game.add_child(light)
	return light


func _teardown() -> void:
	_api.game.arena.free()
	_api.game.free()


func test_profile_applies_to_environment_and_lights() -> void:
	var feature: RefCounted = _setup()
	feature.apply()
	assert_true(_environment.fog_enabled, "fog on")
	assert_near(_environment.ambient_light_energy, 0.29, "ambient raised to minimum")
	assert_eq(_environment.ambient_light_color, Color(0.64, 0.74, 0.89), "ambient colour")
	assert_near(_sun.light_energy, 2.12, "brightest light is the sun, capped")
	assert_eq(_sun.light_color, Color(0.89, 0.94, 1.0), "sun colour")
	assert_eq(_fill.light_color, Color(0.53, 0.65, 0.87), "second light is the fill")
	_teardown()


func test_match_end_restores_stock_lighting() -> void:
	var feature: RefCounted = _setup()
	feature.apply()
	feature.apply()
	_api.emit("match_ended")
	assert_eq(_environment.fog_enabled, false, "fog restored")
	assert_near(_environment.ambient_light_energy, 0.1, "ambient restored")
	assert_near(_sun.light_energy, 3.0, "sun restored")
	assert_eq(_sun.light_color, Color(1, 1, 1), "sun colour restored")
	_teardown()


func test_setting_off_reverts_and_on_reapplies() -> void:
	var feature: RefCounted = _setup()
	feature.apply()
	_api.set_setting("hoth_light_on", false)
	assert_eq(_environment.fog_enabled, false, "off restores")
	_api.set_setting("hoth_light_on", true)
	assert_true(_environment.fog_enabled, "on applies again")
	_teardown()


func test_tick_applies_only_in_match_and_when_enabled() -> void:
	var _feature: RefCounted = _setup()  # keep alive: the API holds only a callable
	_api.game.arena.free()
	_api.game.arena = null
	_api.emit("tick", 5.0)
	assert_eq(_environment.fog_enabled, false, "no match, no change")
	_api.game.arena = Node3D.new()
	_api.emit("tick", 5.0)
	assert_true(_environment.fog_enabled, "applied during match")
	_teardown()
