extends HBoxContainer

const DROP_DISTANCE := 24.0
const DROP_DURATION := 0.35

@onready var hearts: Array[TextureRect] = [
	$Slot1/Heart1,
	$Slot2/Heart2,
	$Slot3/Heart3,
]

@onready var shown_health: int = hearts.size()
var drop_tweens: Dictionary = {}

func _ready() -> void:
	SignalBus.player_health_changed.connect(_update_hearts)

func _update_hearts(health: int, _max_health: int) -> void:
	var remaining := clampi(health, 0, hearts.size())
	for i in range(shown_health - 1, remaining - 1, -1):
		var heart := hearts[i]
		var delay := (shown_health - 1 - i) * DROP_DURATION
		var tween := create_tween().set_parallel(true)
sd		tween.tween_property(heart, "position:y", DROP_DISTANCE, DROP_DURATION).set_delay(delay)
		tween.tween_property(heart, "modulate:a", 0.0, DROP_DURATION).set_delay(delay)
		drop_tweens[i] = tween

	# Put hearts back if health is restored.
	for i in range(shown_health, remaining):
		if drop_tweens.has(i):
			drop_tweens[i].kill()
			drop_tweens.erase(i)
		hearts[i].position.y = 0.0
		hearts[i].modulate.a = 1.0

	shown_health = remaining
