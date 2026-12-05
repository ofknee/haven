extends Control

const DROP_DISTANCE := 24.0
const DROP_DURATION := 0.35

@onready var hearts: Array[TextureRect] = [$Heart1, $Heart2, $Heart3]
@onready var shown_health: int = hearts.size()

var start_positions: Array[Vector2] = []
var drop_tweens: Dictionary = {}


func _ready() -> void:
	for heart in hearts:
		start_positions.append(heart.position)
	SignalBus.player_health_changed.connect(_update_hearts)



func _update_hearts(health: int, _max_health: int) -> void:
	var remaining := clampi(health, 0, hearts.size())

	for i in range(shown_health - 1, remaining - 1, -1):
		var heart := hearts[i]
		var delay := (shown_health - 1 - i) * DROP_DURATION
		var target_y := start_positions[i].y + DROP_DISTANCE
		var tween := create_tween().set_parallel(true)
		tween.tween_property(heart, "position:y", target_y, DROP_DURATION).set_delay(delay)
		tween.tween_property(heart, "modulate:a", 0.0, DROP_DURATION).set_delay(delay)
		drop_tweens[i] = tween

	for i in range(shown_health, remaining):
		if drop_tweens.has(i):
			drop_tweens[i].kill()
			drop_tweens.erase(i)

		hearts[i].position = start_positions[i]
		hearts[i].modulate.a = 1.0

	shown_health = remaining
