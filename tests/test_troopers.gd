extends "res://tests/test_case.gd"

const FakeApi := preload("res://tests/fakes/fake_api.gd")
const FakeGame := preload("res://tests/fakes/fake_game.gd")
const FakeSoldier := preload("res://tests/fakes/soldier.gd")
const STEP := 0.3

var _api: RefCounted
var _core: RefCounted  # held like main.gd does, the API keeps only callables
var _soldiers: Array[Node] = []


func _setup() -> RefCounted:
	_api = FakeApi.new()
	_api.mod_dir = "res://mods/sw_units/"
	_api.game = FakeGame.new()
	_core = _api.load_script("../sw_core/core.gd").new(_api)
	return _api.load_script("features/troopers/troopers.gd").new(_api, _core)


func _spawn() -> Node:
	var soldier: Node = FakeSoldier.new()
	_soldiers.append(soldier)
	_api.emit("node_added", soldier)
	return soldier


func _teardown() -> void:
	for soldier: Node in _soldiers:
		soldier.free()
	_api.game.free()


func test_waits_until_soldier_is_set_up() -> void:
	var troopers: RefCounted = _setup()
	var soldier: Node = _spawn()
	_api.emit("tick", STEP)
	assert_eq(troopers.detected_counts(), {}, "not reported before setup")
	soldier.finish_setup(0, 1)
	_api.emit("tick", STEP)
	assert_eq(troopers.detected_counts(), {1: 1}, "reported with its class once ready")
	_api.emit("tick", STEP)
	assert_eq(troopers.detected_counts(), {1: 1}, "reported only once")
	_teardown()


func test_ignores_opfor_and_other_nodes() -> void:
	var troopers: RefCounted = _setup()
	_spawn().finish_setup(1, 0)
	var other := Node3D.new()
	_api.emit("node_added", other)
	_api.emit("tick", STEP)
	assert_eq(troopers.detected_counts(), {}, "only BLUFOR soldiers count")
	other.free()
	_teardown()


func test_gives_up_on_soldiers_that_never_finish() -> void:
	var troopers: RefCounted = _setup()
	_spawn()
	for i: int in 30:
		_api.emit("tick", STEP)
	assert_eq(troopers._watch.pending_count(), 0, "queue drained after timeout")
	assert_eq(_api.warnings.size(), 1, "timeout logged once")
	_teardown()


func test_freed_soldier_leaves_queue() -> void:
	var troopers: RefCounted = _setup()
	_spawn().free()
	_soldiers.clear()
	_api.emit("tick", STEP)
	assert_eq(troopers._watch.pending_count(), 0, "freed soldier dropped")
	_teardown()


func test_match_start_scans_existing_soldiers() -> void:
	var troopers: RefCounted = _setup()
	var soldier: Node = FakeSoldier.new()
	_soldiers.append(soldier)
	soldier.finish_setup(0, 2)
	_api.game.soldiers = [soldier]
	_api.emit("match_started")
	_api.emit("tick", STEP)
	assert_eq(troopers.detected_counts(), {2: 1}, "soldier present at start is found")
	_teardown()
