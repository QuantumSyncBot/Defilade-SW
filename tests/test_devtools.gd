extends "res://tests/test_case.gd"

const FakeApi := preload("res://tests/fakes/fake_api.gd")


func test_probe_compiles_and_registers_events() -> void:
	var api: RefCounted = FakeApi.new()
	var core: RefCounted = api.load_script("../sw_core/core.gd").new(api)
	var host := Node.new()
	var probe_script: GDScript = api.load_script("../sw_devtools/probes/adapter_probe.gd")
	assert_true(probe_script != null, "probe compiles")
	probe_script.new(api, core, host)
	assert_true(api.listeners.has("match_started"), "listens for match start")
	host.free()
