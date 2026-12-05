extends TextureProgressBar

func _ready() -> void:
	min_value = 0
	max_value = 100
	value = 100
	SignalBus.dialate_time.connect(hide)
	SignalBus.time_finished.connect(hide)
	hide()
