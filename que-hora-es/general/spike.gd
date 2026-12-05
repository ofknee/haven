extends Area2D

const DAMAGE_FRAME := 4

var spikes_up : bool = false
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@export var damage := 1

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	anim.frame = 0

	if not anim.frame_changed.is_connected(_on_frame_changed):
		anim.frame_changed.connect(_on_frame_changed)
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	if not body_exited.is_connected(_on_body_exited):
		body_exited.connect(_on_body_exited)


func activate() -> void:
	if spikes_up:
		return
	spikes_up = true
	anim.play()
	#wave effect
	await get_tree().create_timer(0.2).timeout
	for spike in get_tree().get_nodes_in_group("spikes"):
		if spike != self and not spike.spikes_up:
			if global_position.distance_to(spike.global_position) <= 36.0:
				spike.activate()


func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		body.enter_spikes()
		activate()
		if anim.frame == DAMAGE_FRAME:
			body.take_spike_hit(damage)
func _on_body_exited(body: Node2D) -> void:
	if body is Player:
		body.exit_spikes()

func _on_frame_changed() -> void:
	if anim.frame != DAMAGE_FRAME:
		return

	for body in get_overlapping_bodies():
		if body is Player:
			body.take_spike_hit(damage)
