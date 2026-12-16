extends Node
## Runs every tests/test_*.gd headless and quits with exit code 1 on failure.

const TEST_DIR := "res://tests/"


func _ready() -> void:
	var failed: int = 0
	var passed: int = 0
	for file: String in DirAccess.get_files_at(TEST_DIR):
		if not (file.begins_with("test_") and file.ends_with(".gd")) or file == "test_case.gd":
			continue
		var script: GDScript = load(TEST_DIR + file)
		for method: Dictionary in script.get_script_method_list():
			if not String(method.name).begins_with("test_"):
				continue
			print("RUN %s.%s" % [file, method.name])
			var case: RefCounted = script.new()
			case.call(method.name)
			if case.failures.is_empty():
				passed += 1
			else:
				failed += 1
				for failure: String in case.failures:
					print("FAIL %s.%s: %s" % [file, method.name, failure])
	print("RESULT passed=%d failed=%d" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)
