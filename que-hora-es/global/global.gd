extends Node

enum States {
	START,
	GAME,
}
signal state_changed(new_state:States)
var state: States = States.START :
	set(val):
		if state != val: return
		state = val
		state_changed.emit(val)


var wood: int = 0

## Increment the level by a certain amount, 
## usually +1 or -1 for next or prev level
signal increment_level(increment: int)
func _ready() -> void:
	self.increment_level.connect(func(increment):
		level = clampi(level + increment, 1, SceneDatabase.get_num_levels())
		print("Incremented level by %s to %s"% [increment, level])
	)
	restart_game.emit()

signal level_change(new_level: int)
var level : int = 1:
	set(val):
		level = val
		# transition_to_scene(level)
		level_change.emit(val)


func transition_to_scene(scene_name: SceneDatabase.Scene) -> void:
	var packed_scene := SceneDatabase.get_scene(scene_name)
	get_tree().change_scene_to_packed(packed_scene)
	pass

@warning_ignore("unused_signal")
signal restart_game
