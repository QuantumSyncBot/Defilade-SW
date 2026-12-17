extends RefCounted
## Stand-in for DefiladeAPI. Compiles scripts from source exactly like
## DefiladeSE does, so tests catch preload or class_name use in the library.

var mod_dir: String = "res://mods/sw_test/"
var game: Node
var warnings: Array[String] = []
var listeners: Dictionary = {}
var settings: Dictionary = {}


func get_game() -> Node:
	return game


func log_info(_message: String) -> void:
	pass


func log_warn(message: String) -> void:
	warnings.append(message)


func register_setting(key: String, spec: Dictionary) -> Variant:
	return settings.get_or_add(key, spec.get("default"))


func get_setting(key: String, default_value: Variant = null) -> Variant:
	return settings.get(key, default_value)


func set_setting(key: String, value: Variant) -> void:
	settings[key] = value
	emit("setting_changed", {"mod_id": "sw_test", "key": key, "value": value})


func load_json(path: String, default_value: Variant = {}) -> Variant:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(resolve_path(path)))
	return parsed if parsed != null else default_value


func on(event_name: String, callback: Callable) -> void:
	listeners.get_or_add(event_name, []).append(callback)


func emit(event_name: String, payload: Variant = null) -> void:
	for callback: Callable in listeners.get(event_name, []):
		if callback.is_valid():  # DefiladeSE skips dead callables the same way
			callback.call(payload)


func resolve_path(path: String) -> String:
	return (mod_dir + path).simplify_path()


func load_script(path: String) -> GDScript:
	if not FileAccess.file_exists(resolve_path(path)):
		return null  # DefiladeSE logs an error and returns null as well
	var script := GDScript.new()
	script.source_code = FileAccess.get_file_as_string(resolve_path(path))
	return script if script.reload(false) == OK else null
