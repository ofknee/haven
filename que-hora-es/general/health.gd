extends Control

const HIT_HOLD := 0.06
const FALL_TIME := 0.26
const FALL_DISTANCE := 18.0

@onready var hurt_sound: AudioStreamPlayer = $Hurt
@onready var hearts: Array[TextureRect] = [
	$Heart1, $Heart2, $Heart3,
	$Heart4, $Heart5, $Heart6,
	$Heart7, $Heart8, $Heart9,
] # kachow
@onready var shown_health: int = hearts.size()

var start_positions: Array[Vector2] = []
var drop_tweens: Dictionary = {}


func _ready() -> void:
	for heart in hearts:
		start_positions.append(heart.position)

	SignalBus.player_health_changed.connect(_update_hearts)


func _update_hearts(health: int, _max_health: int) -> void:
	var remaining := clampi(health, 0, hearts.size())

	if remaining < shown_health:
		hurt_sound.play()

	for i in range(shown_health - 1, remaining - 1, -1):
		var delay: float = (shown_health - 1 - i) * (HIT_HOLD + FALL_TIME)
		_drop_heart(i, delay)

	for i in range(shown_health, remaining):
		if drop_tweens.has(i):
			drop_tweens[i].kill()
			drop_tweens.erase(i)

		hearts[i].position = start_positions[i]
		hearts[i].modulate.a = 1.0

	shown_health = remaining


func _drop_heart(index: int, delay: float) -> void:
	var heart := hearts[index]
	var target_y := start_positions[index].y + FALL_DISTANCE
	var tween := create_tween()
	drop_tweens[index] = tween

	tween.tween_interval(delay + HIT_HOLD)
	tween.tween_property(heart, "position:y", target_y, FALL_TIME).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(heart, "modulate:a", 0.0, 0.17).set_delay(0.09)
