extends "res://tests/test_case.gd"

const FakeApi := preload("res://tests/fakes/fake_api.gd")
const FakeGame := preload("res://tests/fakes/fake_game.gd")


func _adapter(api: RefCounted) -> RefCounted:
	return api.load_script("../sw_core/game_adapter.gd").new(api)


func test_without_game_returns_safe_defaults() -> void:
	var api: RefCounted = FakeApi.new()
	var adapter: RefCounted = _adapter(api)
	assert_eq(adapter.in_match(), false, "no match")
	assert_eq(adapter.soldiers(), [], "empty list")
	assert_eq(adapter.player_team(), 0, "default team")


func test_reads_game_properties() -> void:
	var api: RefCounted = FakeApi.new()
	api.game = FakeGame.new()
	api.game.arena = Node3D.new()
	api.game.soldiers = [1, 2]
	var adapter: RefCounted = _adapter(api)
	assert_true(adapter.in_match(), "arena means match")
	assert_eq(adapter.soldiers(), [1, 2], "soldiers")
	assert_eq(adapter.player_team(), 1, "team")
	api.game.arena.free()
	api.game.free()


func test_missing_property_warns_once() -> void:
	var api: RefCounted = FakeApi.new()
	api.game = FakeGame.new()
	var adapter: RefCounted = _adapter(api)
	assert_eq(adapter.map(), null, "missing map")
	adapter.map()
	assert_eq(api.warnings.size(), 1, "one warning")
	api.game.free()


func test_call_checked_respects_default_arguments() -> void:
	var api: RefCounted = FakeApi.new()
	var game: Node = FakeGame.new()
	var adapter: RefCounted = _adapter(api)
	assert_eq(adapter.call_checked(game, &"spawn_unit", [1, Vector3.ZERO]) != null, true, "2 args")
	assert_eq(adapter.call_checked(game, &"spawn_unit", [1]), null, "too few")
	assert_eq(adapter.call_checked(game, &"nope"), null, "missing method")
	assert_eq(api.warnings.size(), 2, "both mismatches reported")
	game.free()


func test_read_checked_reports_missing_property() -> void:
	var api: RefCounted = FakeApi.new()
	var game: Node = FakeGame.new()
	var adapter: RefCounted = _adapter(api)
	assert_eq(adapter.read_checked(game, &"player_team"), 1, "existing property")
	assert_eq(adapter.read_checked(game, &"nope", -1), -1, "fallback")
	assert_eq(api.warnings.size(), 1, "missing property reported")
	game.free()
