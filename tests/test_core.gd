extends "res://tests/test_case.gd"

const FakeApi := preload("res://tests/fakes/fake_api.gd")


func test_match_end_reverts_match_changes() -> void:
	var api: RefCounted = FakeApi.new()
	var core: RefCounted = api.load_script("../sw_core/core.gd").new(api)
	var node := Node3D.new()
	core.lifecycle.set_visible(node, false)
	api.emit("match_ended")
	assert_true(node.visible, "reverted on match end")
	node.free()


func test_shutdown_reverts_everything() -> void:
	var api: RefCounted = FakeApi.new()
	var core: RefCounted = api.load_script("../sw_core/core.gd").new(api)
	var node := Node3D.new()
	core.lifecycle.set_visible(node, false, core.lifecycle.Scope.MOD)
	core.shutdown()
	assert_true(node.visible, "reverted on shutdown")
	node.free()


func test_every_runs_on_its_interval() -> void:
	var api: RefCounted = FakeApi.new()
	var core: RefCounted = api.load_script("../sw_core/core.gd").new(api)
	var calls: Array[float] = []
	core.every(1.0, func(elapsed: float) -> void: calls.append(elapsed))
	api.emit("tick", 0.6)
	api.emit("tick", 0.6)
	api.emit("tick", 0.6)
	assert_eq(calls.size(), 1, "fires once per interval")
	assert_near(calls[0], 1.2, "passes the time since the last call")


func test_switch_off_reverts_and_on_applies_in_match() -> void:
	var api: RefCounted = FakeApi.new()
	api.game = Node.new()
	var core: RefCounted = api.load_script("../sw_core/core.gd").new(api)
	var feature_lifecycle: RefCounted = core.create_lifecycle()
	var node := Node3D.new()
	var applied: Array[bool] = []
	var apply := func() -> void:
		applied.append(true)
		feature_lifecycle.set_visible(node, false)
	core.add_switch("demo_on", {"type": "bool", "default": true}, feature_lifecycle, apply)
	assert_true(core.is_on("demo_on"), "default from spec")
	apply.call()
	api.set_setting("demo_on", false)
	assert_true(node.visible, "off reverts the feature")
	api.set_setting("demo_on", true)
	assert_eq(applied.size(), 1, "no match, nothing applied")
	node.free()
	api.game.free()


func test_load_features_passes_api_and_core() -> void:
	var api: RefCounted = FakeApi.new()
	api.mod_dir = "res://mods/sw_units/"
	var core: RefCounted = api.load_script("../sw_core/core.gd").new(api)
	core.load_features(["features/troopers/troopers.gd", "features/missing.gd"])
	assert_eq(core._features.size(), 1, "valid feature created")
	assert_eq(api.warnings.size(), 1, "broken path reported")
