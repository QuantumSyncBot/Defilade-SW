extends RefCounted
## Stand-in for DefiladeAPI. Compiles scripts from source exactly like
## DefiladeSE does, so tests catch preload or class_name use in the library.

const MOD_DIR := "res://mods/sw_test/"

var game: Node
var warnings: Array[String] = []
var listeners: Dictionary = {}


func get_game() -> Node:
	return game


func log_warn(message: String) -> void:
	warnings.append(message)


func on(event_name: String, callback: Callable) -> void:
	listeners.get_or_add(event_name, []).append(callback)


func emit(event_name: String, payload: Variant = null) -> void:
	for callback: Callable in listeners.get(event_name, []):
		callback.call(payload)


func resolve_path(path: String) -> String:
	return (MOD_DIR + path).simplify_path()


func load_script(path: String) -> GDScript:
	var script := GDScript.new()
	script.source_code = FileAccess.get_file_as_string(resolve_path(path))
	return script if script.reload(false) == OK else null
