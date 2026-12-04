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



signal level_change(new_level: int)
var level : int:
	set(val):
		level = val
		# transition_to_scene(level)
		level_change.emit(val)


func transition_to_scene(scene_name: SceneDatabase.Scene) -> void:
	var packed_scene := SceneDatabase.get_scene(scene_name)
	get_tree().change_scene_to_packed(packed_scene)
	pass
