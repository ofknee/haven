extends Node2D

@export var player_sprite: AnimatedSprite2D
@export var playback_speed: float = 0.3
@export var return_time: float = 0.35 
@onready var ghost_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var ghost_base_modulate: Color = ghost_sprite.modulate

var history: Array[Dictionary] = []
var record_time: float = 0.0
var playback_time: float = 0.0
var recording := false
var sprite_offset := Vector2.ZERO
var ghost_tween: Tween


func _ready() -> void:
	SignalBus.dialate_time.connect(start_recording)
	SignalBus.time_finished.connect(stop_recording)
	SignalBus.player_spawned_at.connect(_on_level_spawned)
	hide()
	
	SignalBus.level_spawned.connect(_on_level_spawned)

func _on_level_spawned(spawn_position: Vector2) -> void:
	if not recording:
		return

	ghost_sprite.global_position = spawn_position + sprite_offset
	SignalBus.time_finished.emit()

func start_recording() -> void:
	if ghost_tween:
		ghost_tween.kill()
	ghost_sprite.modulate = ghost_base_modulate
	history.clear()
	record_time = 0.0
	playback_time = 0.0
	recording = true
	sprite_offset = player_sprite.global_position - player_sprite.get_parent().global_position
	record_frame()
	ghost_sprite.sprite_frames = player_sprite.sprite_frames
	ghost_sprite.pause()
	ghost_sprite.global_transform = player_sprite.global_transform
	show()


func stop_recording() -> void:
	if not recording:
		return
	var last_position := ghost_sprite.global_position - sprite_offset
	recording = false  
	SignalBus.revert.emit(last_position)

	ghost_tween = create_tween()
	ghost_tween.tween_property(ghost_sprite, "scale", ghost_sprite.scale * 1.4, return_time * 0.4)\
		.set_delay(return_time * 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	ghost_tween.parallel().tween_property(ghost_sprite, "modulate:a", 0.0, return_time * 0.4)\
		.set_delay(return_time * 0.6)
	ghost_tween.tween_callback(_finish_return)


func _finish_return() -> void:
	hide()
	ghost_sprite.modulate = ghost_base_modulate


func _process(delta: float) -> void:
	if not recording:
		return
	record_time += delta
	record_frame()
	playback_time += delta * playback_speed

	while history.size() > 1 and history[1]["time"] <= playback_time:
		history.pop_front()

	var frame: Dictionary = history[0]
	var ghost_transform: Transform2D = frame["transform"]

	if history.size() > 1:
		var next_frame: Dictionary = history[1]
		var frame_duration: float = next_frame["time"] - frame["time"]

		if frame_duration > 0.0:
			var weight := clampf(
				(playback_time - frame["time"]) / frame_duration,
				0.0,
				1.0
			)
			ghost_transform = ghost_transform.interpolate_with(
				next_frame["transform"],
				weight
			)

	ghost_sprite.animation = frame["animation"]
	ghost_sprite.set_frame_and_progress(frame["frame"], frame["frame_progress"])
	ghost_sprite.flip_h = frame["flip_h"]
	ghost_sprite.flip_v = frame["flip_v"]
	ghost_sprite.offset = frame["offset"]
	ghost_sprite.centered = frame["centered"]
	ghost_sprite.global_transform = ghost_transform


func record_frame() -> void:
	history.append({
		"time": record_time,
		"transform": player_sprite.global_transform,
		"animation": player_sprite.animation,
		"frame_progress": player_sprite.frame_progress,
		"frame": player_sprite.frame,
		"flip_h": player_sprite.flip_h,
		"flip_v": player_sprite.flip_v,
		"offset": player_sprite.offset,
		"centered": player_sprite.centered
	})
