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
