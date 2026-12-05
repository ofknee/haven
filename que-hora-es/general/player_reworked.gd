extends CharacterBody2D
class_name Player

@export var instructions_popup: Control

@export var speed := 100.0
@export var speed_boost := 1.5
@onready var sprite: AnimatedSprite2D = $cat
@onready var coll : CollisionShape2D = $CollisionShape2D
@onready var collision_pos : Vector2 = coll.position
@export var max_health := 10
@onready var health = max_health
var phasing := false

var spike_contacts := 0
var hit_by_spikes := false


func _ready() -> void:
	SignalBus.dialate_time.connect(start_phase)
	SignalBus.revert.connect(end_phase)
	SignalBus.player_spawned_at.connect(func(spawn_pos:Vector2):
		self.global_position = spawn_pos
	)


func start_phase() -> void:
	phasing = true


func end_phase(last_position: Vector2) -> void:
	if not phasing:
		return
	phasing = false
	global_position = last_position
	velocity = Vector2.ZERO


func _physics_process(_delta: float) -> void:
	if is_instance_valid(instructions_popup) and instructions_popup.is_visible_in_tree():
		velocity = Vector2.ZERO
		return
	if phasing:
		if Input.is_action_just_pressed("ui_accept"):
			SignalBus.time_finished.emit()
	elif Input.is_action_just_pressed("timeo"):
		SignalBus.dialate_time.emit()

	var dir := Input.get_vector("left", "right", "up", "down")
	velocity = dir * speed * (speed_boost if phasing else 1.0)
	move_and_slide()
	_update_animation(dir)

	update_collisions(sprite.animation)


func _update_animation(dir: Vector2) -> void:
	if dir == Vector2.ZERO:
		sprite.stop()
		return

	if abs(dir.x) > abs(dir.y):
		sprite.flip_h = dir.x > 0
		sprite.play("left")
	else:
		sprite.flip_h = false
		sprite.play("up" if dir.y < 0 else "down")


func update_collisions(current_anim : String):
	if current_anim == "up":
		coll.position.y = collision_pos.y - 20
		coll.position.x = collision_pos.x
	elif sprite.flip_h == true:
		coll.position.y = collision_pos.y
		coll.position.x = collision_pos.x + 25
	else:
		coll.position = collision_pos


func damage(amount: int) -> void:
	health -= amount
	print("Ow. new player health: %s" % health)
	SignalBus.player_health_changed.emit(health, max_health)
	if health <= 0:
		SignalBus.player_died.emit()


func enter_spikes() -> void:
	spike_contacts += 1


func exit_spikes() -> void:
	spike_contacts = maxi(spike_contacts - 1, 0)
	_reset_spike_hit.call_deferred()


func _reset_spike_hit() -> void:
	if spike_contacts == 0:
		hit_by_spikes = false


func take_spike_hit(amount: int) -> void:
	if hit_by_spikes:
		return

	hit_by_spikes = true
	damage(amount)
