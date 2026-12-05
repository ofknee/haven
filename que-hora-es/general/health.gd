extends Control

const POP_TIME := 0.09
const FALL_TIME := 0.38

@onready var hearts: Array[TextureRect] = [$Heart1, $Heart2, $Heart3]
@onready var shown_health: int = hearts.size()

var start_positions: Array[Vector2] = []
var start_scales: Array[Vector2] = []
var start_rotations: Array[float] = []
var drop_tweens: Dictionary = {}


func _ready() -> void:
	for heart in hearts:
		start_positions.append(heart.position)
		start_scales.append(heart.scale)
		start_rotations.append(heart.rotation)

	SignalBus.player_health_changed.connect(_update_hearts)


func _update_hearts(health: int, _max_health: int) -> void:
	var remaining := clampi(health, 0, hearts.size())

	for i in range(shown_health - 1, remaining - 1, -1):
		var delay := (shown_health - 1 - i) * (POP_TIME + FALL_TIME)
		_drop_heart(i, delay)

	for i in range(shown_health, remaining):
		if drop_tweens.has(i):
			drop_tweens[i].kill()
			drop_tweens.erase(i)

		var heart := hearts[i]
		heart.position = start_positions[i]
		heart.scale = start_scales[i]
		heart.rotation = start_rotations[i]
		heart.modulate.a = 1.0

	shown_health = remaining


func _drop_heart(i: int, delay: float) -> void:
	var heart := hearts[i]
	var start := start_positions[i]
	var original_scale := start_scales[i]
	var original_rotation := start_rotations[i]
	var direction := 1.0 if i % 2 == 0 else -1.0
	heart.pivot_offset = heart.size * 0.5

	var tween := create_tween()
	drop_tweens[i] = tween

	if delay > 0.0:
		tween.tween_interval(delay)

	tween.tween_property(heart, "position", start + Vector2(0, -7), POP_TIME).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tween.parallel().tween_property(heart, "scale", original_scale * Vector2(1.2, 0.85), POP_TIME)

	var landing := start + Vector2(13 * direction, 34)
	tween.tween_property(heart, "position", landing, FALL_TIME).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.parallel().tween_property(heart, "rotation", original_rotation + deg_to_rad(40 * direction), FALL_TIME)
	tween.parallel().tween_property(heart, "scale", original_scale * 0.55, FALL_TIME)
	tween.parallel().tween_property(heart, "modulate:a", 0.0, 0.28).set_delay(0.10)
