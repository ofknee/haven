extends Node2D
class_name Level

# @export var id: int = 1
@export var spawnpoint: Marker2D

## Returns GLOBAL position that cat spawns at
func get_spawn_pos() -> Vector2:
	if spawnpoint:
		return spawnpoint.global_position
	push_warning("Level doesn't have spawnpoint, spawning at ZERO")
	return Vector2.ZERO
	
