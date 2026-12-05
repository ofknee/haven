extends Node2D

@export var levels : Array[PackedScene]
@export var transition: Control
var instances : Array[Level] = []
var current : Node
var t: Tween

func _ready() -> void:
	# set levels up as nodes
	for scene in levels:
			instances.append(scene.instantiate())
	#load starting level
	Global.level_change.connect(update_level)
	Global.restart_game.connect(_on_game_start)
	_on_game_start()
	transition.show()
	transition.modulate.a = 0.0
func _on_game_start() -> void:
	for child in get_children(): child.queue_free()
	update_level(Global.level)
	pass

#shortcut to switch levels
func _unhandled_input(event: InputEvent) -> void:
	if not OS.is_debug_build(): return
	if event.is_action_pressed("next_level"):
		Global.increment_level.emit(1)
	elif event.is_action_pressed("back_level"):
		Global.increment_level.emit(-1)
 # clamps from going out of bounds!!

#redraw level map
func update_level (new_level  : int):
	if t and t.is_running(): t.kill()
	t = create_tween().set_trans(Tween.TRANS_QUINT)
	t.set_ease(Tween.EASE_OUT).set_parallel(false)
	t.tween_property(transition, "modulate:a", 1.0, 0.7)
	t.tween_callback(func():
		var next = SceneDatabase.get_scene(new_level).instantiate()
		if next == current:
			return   # out of bounds levels
		if current:
			remove_child(current)
		current = next
		SignalBus.player_spawned_at.emit(current.get_spawn_pos())
		add_child(current)
	)
	t.tween_property(transition, "modulate:a", 0.0, 0.7)
