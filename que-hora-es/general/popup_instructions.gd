extends MarginContainer

@export var text_list: Array[String]
@export_range(1.0, 120.0) var characters_per_second: float = 40.0
@export_range(1, 10) var characters_per_blip: int = 3

@onready var text_node: RichTextLabel = $NinePatchRect/MarginContainer/RichTextLabel
@onready var text_sound = $Text
@onready var next_sound = $Next

var iteration: int = 0
var character_progress: float = 0.0
var total_characters: int = 0


func _ready() -> void:
	set_process(false)

	if text_list.is_empty():
		hide()
		return

	_start_line()
	show()


func _start_line() -> void:
	text_node.text = text_list[iteration]
	text_node.visible_characters = 0
	total_characters = text_node.get_total_character_count()
	character_progress = 0.0
	set_process(total_characters > 0)


func _process(delta: float) -> void:
	var previous_count: int = text_node.visible_characters
	character_progress += delta * characters_per_second
	var visible_count: int = mini(int(character_progress), total_characters)
	text_node.visible_characters = visible_count
	# Play one blip when we cross the next group of characters.
	if visible_count % characters_per_blip < visible_count - previous_count:
		text_sound.pitch_scale = randf_range(0.5, 1.5)
		text_sound.play()
	if visible_count >= total_characters:
		set_process(false)


func _on_exit_button_pressed() -> void:
	next()


func next() -> void:
	if iteration >= text_list.size():
		return
	next_sound.play()

	if is_processing():
		text_node.visible_characters = total_characters
		text_sound.stop()
		set_process(false)
		return

	iteration += 1
	if iteration >= text_list.size():
		hide()
		return

	_start_line()
