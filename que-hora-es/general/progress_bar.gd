extends TextureProgressBar

@export var duration: float = 10.0

@onready var timer: Timer = $Timer


func _ready() -> void:
	timer.one_shot = true
	timer.wait_time = duration
	timer.timeout.connect(_on_timer_timeout)

	min_value = 0
	max_value = duration
	step = 0.0 
	value = duration

	SignalBus.dialate_time.connect(_on_time_started)
	SignalBus.time_finished.connect(_on_time_finished)
	hide()
	set_process(false)


func _on_time_started() -> void:
	value = duration
	timer.start()
	set_process(true)
	show()


func _on_time_finished() -> void:
	timer.stop()
	set_process(false)
	hide()


func _process(_delta: float) -> void:
	value = timer.time_left


func _on_timer_timeout() -> void:
	SignalBus.time_finished.emit()
