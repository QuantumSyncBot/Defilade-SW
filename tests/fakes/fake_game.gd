extends Node
## Mimics the parts of game.gd that the adapter reads.

var arena: Node3D
var camera: Camera3D
var player_team: int = 1
var soldiers: Array = []
var squads: Array = []
var vehicles: Array = []


func spawn_unit(team: int, at: Vector3, kind: String = "rifle") -> String:
	return "%d:%s:%s" % [team, at, kind]
