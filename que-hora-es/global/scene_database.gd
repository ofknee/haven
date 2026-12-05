extends Node

const DEFAULT_SCENE = Scene.LEVEL_1
enum Scene {
	# START,
	LEVEL_1=1,
	LEVEL_2=2,
	LEVEL_3=3,
	LEVEL_4=4,
	LEVEL_5=5,
}

var scenes = {
	Scene.LEVEL_1: preload("res://general/levels/level_1.tscn"),
	Scene.LEVEL_2: preload("res://general/levels/level_2.tscn"),
	Scene.LEVEL_3: preload("res://general/levels/level_3.tscn"),
	Scene.LEVEL_4: preload("res://general/levels/level_4.tscn"),
	Scene.LEVEL_5: preload("res://general/levels/level_5.tscn"),
}
func get_scene(scene:Scene) -> PackedScene:
	if scenes.has(scene):
		return scenes.get(scene)
	else: 
		print("Failed to get scene #(%s), returning scene#(%s)" % [scene, DEFAULT_SCENE])
		return scenes.get(DEFAULT_SCENE)

func get_num_levels() -> int:
	return scenes.keys().size()
