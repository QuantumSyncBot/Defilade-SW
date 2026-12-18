extends RefCounted
## Records every change a mod makes to the game so it can be undone.
##
## Every change lasts until the match ends or the mod unloads. Reverting runs
## in reverse order, skips objects that no longer exist and is safe to repeat.
## A property is remembered with its value from the first change only, so
## repeated edits still restore the game's original state.
## [method prune] drops entries of objects the game has freed in the meantime,
## so a long match with many short-lived units does not pile up undo entries.

var _entries: Array[Dictionary] = []
var _recorded: Dictionary = {}


func set_property(target: Object, property: StringName, value: Variant) -> void:
	if not _is_alive(target):
		return
	var key: String = "%d:%s" % [target.get_instance_id(), property]
	if not _recorded.has(key):
		_recorded[key] = true
		var undo: Callable = _restore_property.bind(target, property, target.get(property), key)
		_push(undo, target, key)
	target.set(property, value)


func set_visible(node: Node3D, visible: bool) -> void:
	set_property(node, &"visible", visible)


func set_material_override(geometry: GeometryInstance3D, material: Material) -> void:
	set_property(geometry, &"material_override", material)


func set_surface_material(mesh_instance: MeshInstance3D, surface: int, material: Material) -> void:
	if not _is_alive(mesh_instance):
		return
	var key: String = "%d:surface:%d" % [mesh_instance.get_instance_id(), surface]
	if not _recorded.has(key):
		_recorded[key] = true
		var original: Material = mesh_instance.get_surface_override_material(surface)
		_push(_restore_surface.bind(mesh_instance, surface, original, key), mesh_instance, key)
	mesh_instance.set_surface_override_material(surface, material)


func set_instance_transform(multimesh: MultiMesh, index: int, xform: Transform3D) -> void:
	if multimesh == null:
		return
	var key: String = "%d:instance:%d" % [multimesh.get_instance_id(), index]
	if not _recorded.has(key):
		_recorded[key] = true
		var original: Transform3D = multimesh.get_instance_transform(index)
		_push(_restore_instance.bind(multimesh, index, original, key), multimesh, key)
	multimesh.set_instance_transform(index, xform)


## Adds [param child] to [param parent] and frees it again on revert.
func add_node(parent: Node, child: Node) -> Node:
	parent.add_child(child)
	_push(_free_node.bind(child), child)
	return child


## Registers custom undo logic for changes the helpers above do not cover.
func on_revert(undo: Callable) -> void:
	_push(undo)


## Reverts every change, newest first.
func revert() -> void:
	while not _entries.is_empty():
		(_entries.pop_back().undo as Callable).call()


## Drops entries whose object no longer exists; there is nothing left to undo.
func prune() -> void:
	for i: int in range(_entries.size() - 1, -1, -1):
		var entry: Dictionary = _entries[i]
		if entry.has("target") and not is_instance_valid(entry.target):
			_entries.remove_at(i)
			_recorded.erase(entry.key)


func pending_count() -> int:
	return _entries.size()


## [param target] marks entries that [method prune] may drop once it is freed.
func _push(undo: Callable, target: Object = null, key: String = "") -> void:
	var entry: Dictionary = {"undo": undo}
	if target != null:
		entry.target = target
		entry.key = key
	_entries.append(entry)


## Undo targets are untyped: a typed parameter rejects an object the game has freed.
func _restore_property(target: Variant, property: StringName, value: Variant, key: String) -> void:
	_recorded.erase(key)
	if _is_alive(target):
		target.set(property, value)


func _restore_surface(
	mesh_instance: Variant, surface: int, material: Material, key: String
) -> void:
	_recorded.erase(key)
	if _is_alive(mesh_instance):
		mesh_instance.set_surface_override_material(surface, material)


func _restore_instance(multimesh: MultiMesh, index: int, xform: Transform3D, key: String) -> void:
	_recorded.erase(key)
	if is_instance_valid(multimesh) and index < multimesh.instance_count:
		multimesh.set_instance_transform(index, xform)


func _free_node(node: Variant) -> void:
	if _is_alive(node):
		node.queue_free()


func _is_alive(target: Variant) -> bool:
	return target != null and is_instance_valid(target)
