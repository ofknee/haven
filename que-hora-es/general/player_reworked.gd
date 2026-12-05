extends CharacterBody2D
class_name Player

signal repossessed 

@export var instructions_popup: Control

@export var speed := 100.0
@export var speed_boost := 1.0

@export_group("Soul Return")
@export var windup_time := 0.18
@export var return_duration := 0.35
@export var shake_strength := 4.0
@export var hitstop_time := 0.06
@export var whoosh_sound: AudioStream

@onready var sprite: AnimatedSprite2D = $cat
@onready var coll : CollisionShape2D = $CollisionShape2D
@onready var sprite_pos : Vector2 = sprite.position
@onready var sprite_base_scale : Vector2 = sprite.scale
@onready var sprite_base_modulate : Color = sprite.modulate
@export var max_health := 10
@onready var health = max_health
var phasing := false
var returning := false
var in_flight := false
var return_tween: Tween
var arrive_tween: Tween
var hurt_tween: Tween
var shake_tween: Tween

var spike_contacts := 0
var hit_by_spikes := false

const AFTERIMAGE_INTERVAL := 0.045
const AFTERIMAGE_LIFETIME := 0.22
const AFTERIMAGE_TINT := Color(0.50, 0.85, 1.0, 0.52)
const SOUL_TINT := Color(0.65, 0.9, 1.0, 0.75)

var afterimages: Array[Dictionary] = []
var afterimage_cooldown := 0.0


func _ready() -> void:
	SignalBus.dialate_time.connect(start_phase)
	SignalBus.revert.connect(end_phase)
	SignalBus.player_spawned_at.connect(func(spawn_pos:Vector2):
		self.global_position = spawn_pos
	)


func start_phase() -> void:
	phasing = true
	afterimage_cooldown = 0.0


func end_phase(last_position: Vector2) -> void:
	if not phasing:
		return
	phasing = false
	returning = true
	in_flight = false
	velocity = Vector2.ZERO
	afterimage_cooldown = 0.0

	if return_tween:
		return_tween.kill()
	if arrive_tween:
		arrive_tween.kill()
	if hurt_tween:
		hurt_tween.kill()

	return_tween = create_tween()

	return_tween.tween_callback(_play_sfx.bind(whoosh_sound, 1.0))
	return_tween.tween_property(sprite, "scale", sprite_base_scale * Vector2(0.8, 1.25), windup_time)\
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	return_tween.parallel().tween_property(sprite, "modulate", SOUL_TINT, windup_time)

	return_tween.tween_callback(_start_flight)
	return_tween.tween_property(self, "global_position", last_position, return_duration)\
		.set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
	return_tween.parallel().tween_property(sprite, "scale", sprite_base_scale * 0.6, return_duration)
	return_tween.tween_callback(_on_repossessed)


func _start_flight() -> void:
	in_flight = true
	afterimage_cooldown = 0.0


func _on_repossessed() -> void:
	returning = false
	in_flight = false
	velocity = Vector2.ZERO

	sprite.scale = sprite_base_scale * Vector2(1.6, 0.5)
	sprite.modulate = Color(3.0, 3.0, 3.0, 1.0)

	arrive_tween = create_tween()
	arrive_tween.set_parallel(true)
	arrive_tween.tween_property(sprite, "scale", sprite_base_scale, 0.4)\
		.set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	arrive_tween.tween_property(sprite, "modulate", sprite_base_modulate, 0.25)

	_shake_camera(shake_strength, 0.25)
	_hitstop(hitstop_time)
	repossessed.emit()


func _shake_camera(strength: float, duration: float) -> void:
	var cam := get_viewport().get_camera_2d()
	if cam == null:
		return
	if shake_tween:
		shake_tween.kill()
	shake_tween = create_tween()
	shake_tween.tween_method(func(t: float):
		cam.offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * strength * (1.0 - t),
		0.0, 1.0, duration)
	shake_tween.tween_callback(func(): cam.offset = Vector2.ZERO)


func _hitstop(duration: float) -> void:
	if duration <= 0.0:
		return
	Engine.time_scale = 0.05
	await get_tree().create_timer(duration, true, false, true).timeout
	Engine.time_scale = 1.0


func _play_sfx(stream: AudioStream, pitch: float) -> void:
	if stream == null:
		return
	var a := AudioStreamPlayer2D.new()
	a.stream = stream
	a.pitch_scale = pitch
	add_child(a)
	a.play()
	a.finished.connect(a.queue_free)


func _physics_process(delta: float) -> void:
	if is_instance_valid(instructions_popup) and instructions_popup.is_visible_in_tree():
		velocity = Vector2.ZERO
		_update_afterimages(delta, false)
		return
	if returning:
		velocity = Vector2.ZERO
		_update_afterimages(delta, in_flight) 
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
	move_and_slide()
	_update_animation(dir)
	_update_afterimages(delta, phasing and not get_position_delta().is_zero_approx())

	update_collisions(sprite.animation)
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
		sprite.position.y = sprite_pos.y + 20
		sprite.position.x = sprite_pos.x
	elif sprite.flip_h == true:
		sprite.position.y = sprite_pos.y
		sprite.position.x = sprite_pos.x - 25
	else:
		sprite.position = sprite_pos


func damage(amount: int) -> void:
	health -= amount
	print("Ow. new player health: %s" % health)
	SignalBus.player_health_changed.emit(health, max_health)
	_play_hurt_effect()
	if health <= 0:
		SignalBus.player_died.emit()


func _play_hurt_effect() -> void:
	if returning:
		return 

	if hurt_tween:
		hurt_tween.kill()
	sprite.modulate = Color(1.0, 0.35, 0.35, 1.0)
	hurt_tween = create_tween()
	hurt_tween.tween_property(sprite, "modulate", sprite_base_modulate, 0.18)\
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	_shake_camera(1.5, 0.12) #oops maybe should have learned phantom camera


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


func _update_afterimages(delta: float, leave_trail: bool) -> void:
	var needs_redraw := not afterimages.is_empty()

	for i in range(afterimages.size() - 1, -1, -1):
		afterimages[i]["age"] += delta
		if afterimages[i]["age"] >= AFTERIMAGE_LIFETIME:
			afterimages.remove_at(i)

	afterimage_cooldown = maxf(afterimage_cooldown - delta, 0.0)

	if leave_trail and afterimage_cooldown <= 0.0:
		var texture := sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
		if texture:
			var image_transform := sprite.global_transform
			if sprite.flip_h:
				image_transform.x = -image_transform.x
			if sprite.flip_v:
				image_transform.y = -image_transform.y

			var draw_offset := sprite.offset
			if sprite.centered:
				draw_offset -= texture.get_size() * 0.5

			afterimages.append({
				"texture": texture,
				"world_transform": image_transform,
				"offset": draw_offset,
				"age": 0.0,
			})
			afterimage_cooldown = AFTERIMAGE_INTERVAL * (0.35 if returning else 1.0)
			needs_redraw = true

	if needs_redraw:
		queue_redraw()


func _draw() -> void:
	var world_to_local := global_transform.affine_inverse()
	for afterimage in afterimages:
		var tint := AFTERIMAGE_TINT
		tint.a *= 1.0 - float(afterimage["age"]) / AFTERIMAGE_LIFETIME
		draw_set_transform_matrix(world_to_local * afterimage["world_transform"])
		draw_texture(afterimage["texture"], afterimage["offset"], tint)
