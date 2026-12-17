extends "res://tests/test_case.gd"

const LifecycleScript := preload("res://mods/sw_core/lifecycle.gd")


func test_revert_restores_original_after_repeated_changes() -> void:
	var lifecycle: RefCounted = LifecycleScript.new()
	var node := Node3D.new()
	lifecycle.set_visible(node, false)
	lifecycle.set_visible(node, false)
	lifecycle.revert(lifecycle.Scope.MATCH)
	assert_true(node.visible, "visibility restored")
	assert_eq(lifecycle.pending_count(), 0, "no entries left")
	node.free()


func test_match_revert_keeps_mod_scope() -> void:
	var lifecycle: RefCounted = LifecycleScript.new()
	var node := Node3D.new()
	lifecycle.set_property(node, &"position", Vector3.ONE, lifecycle.Scope.MOD)
	lifecycle.set_visible(node, false)
	lifecycle.revert(lifecycle.Scope.MATCH)
	assert_true(node.visible, "match change reverted")
	assert_eq(node.position, Vector3.ONE, "mod change kept")
	lifecycle.revert_all()
	assert_eq(node.position, Vector3.ZERO, "mod change reverted on unload")
	node.free()


func test_reverts_in_reverse_order() -> void:
	var lifecycle: RefCounted = LifecycleScript.new()
	var order: Array[int] = []
	lifecycle.on_revert(func() -> void: order.append(1))
	lifecycle.on_revert(func() -> void: order.append(2))
	lifecycle.revert(lifecycle.Scope.MATCH)
	assert_eq(order, [2, 1] as Array[int], "newest first")


func test_skips_freed_objects() -> void:
	var lifecycle: RefCounted = LifecycleScript.new()
	var node := Node3D.new()
	lifecycle.set_visible(node, false)
	node.free()
	lifecycle.revert(lifecycle.Scope.MATCH)
	assert_eq(lifecycle.pending_count(), 0, "freed object skipped without error")


func test_change_after_revert_is_recorded_again() -> void:
	var lifecycle: RefCounted = LifecycleScript.new()
	var node := Node3D.new()
	lifecycle.set_visible(node, false)
	lifecycle.revert(lifecycle.Scope.MATCH)
	lifecycle.set_visible(node, false)
	lifecycle.revert(lifecycle.Scope.MATCH)
	assert_true(node.visible, "second round restored")
	node.free()


func test_surface_material_restored() -> void:
	var lifecycle: RefCounted = LifecycleScript.new()
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.mesh = BoxMesh.new()
	lifecycle.set_surface_material(mesh_instance, 0, StandardMaterial3D.new())
	lifecycle.revert(lifecycle.Scope.MATCH)
	assert_true(mesh_instance.get_surface_override_material(0) == null, "override removed")
	mesh_instance.free()


func test_instance_transform_restored() -> void:
	var lifecycle: RefCounted = LifecycleScript.new()
	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.instance_count = 2
	var hidden := Transform3D().scaled(Vector3.ZERO)
	lifecycle.set_instance_transform(multimesh, 1, hidden)
	lifecycle.revert(lifecycle.Scope.MATCH)
	assert_eq(multimesh.get_instance_transform(1), Transform3D(), "transform restored")


func test_prune_drops_freed_objects_only() -> void:
	var lifecycle: RefCounted = LifecycleScript.new()
	var kept := Node3D.new()
	var dead := Node3D.new()
	lifecycle.set_visible(kept, false)
	lifecycle.set_visible(dead, false)
	lifecycle.on_revert(func() -> void: pass)
	dead.free()
	lifecycle.prune()
	assert_eq(lifecycle.pending_count(), 2, "freed entry dropped, others kept")
	lifecycle.revert(lifecycle.Scope.MATCH)
	assert_true(kept.visible, "kept object still restored")
	kept.free()
