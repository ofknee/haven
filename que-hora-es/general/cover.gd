extends CanvasLayer

@export var hits_to_trigger: int = 3
@export var pause_game: bool = true
@export var wood_goal: int = 34
@export var final_level: int = 4
@export var start_level: int = 0

@onready var wood_label = $RichTextLabel

var hurt_count := 0
var cover_shown := false


func _ready() -> void:
	hide()
	process_mode = Node.PROCESS_MODE_ALWAYS
	SignalBus.player_hurt.connect(_on_player_hurt)
	SignalBus.player_died.connect(_on_player_died)
	Global.level_change.connect(_on_level_change)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		restart_game()


func _on_player_hurt() -> void:
	hurt_count += 1
	if hurt_count >= hits_to_trigger:
		show_cover("")


func _on_player_died() -> void:
	show_cover("you died\n")


func _on_level_change(new_level: int) -> void:
	if new_level > final_level:
		show_cover("")


func show_cover(prefix: String) -> void:
	if cover_shown:
		return
	cover_shown = true
	wood_label.text = prefix + "%d / %d\nwood found" % [Global.wood, wood_goal]
	show()
	if pause_game:
		get_tree().paused = true


func restart_game() -> void:
	Engine.time_scale = 1.0
	get_tree().paused = false
	Global.wood = 0
	Global.level = start_level
	hurt_count = 0
	cover_shown = false
	hide()
	get_tree().reload_current_scene() 
