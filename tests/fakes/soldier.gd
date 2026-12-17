extends Node3D
## Mimics soldier.gd: team, class and rig arrive a moment after entering the tree.
## The file name matters, the adapter recognises infantry by it.


class SoldierClass:
	extends RefCounted
	var kind: int

	func _init(class_kind: int) -> void:
		kind = class_kind


var team: int = 0
var cls: SoldierClass
var _skel: Skeleton3D
var _model: Node3D


## Fills in what the game sets up after spawning.
func finish_setup(soldier_team: int, kind: int) -> void:
	team = soldier_team
	cls = SoldierClass.new(kind)
	_skel = Skeleton3D.new()
	_model = Node3D.new()
	add_child(_skel)
	add_child(_model)
