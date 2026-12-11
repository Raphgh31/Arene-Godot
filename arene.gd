extends Node2D

const Salle = preload("res://salle.gd")

const RUN_SPEED := 342.0
const RUN_ACCELERATION := 4800.0
const RUN_BRAKING := 6000.0
const STRIDE_DISTANCE := 144.0
const RUN_START_FRAME := 13
const COMBO_FRAME := 18
const SOLO_END_FRAME := 22
const FIRST_HIT_FRAME := 15
const SECOND_HIT_FRAME := 23
const ATTACK_FPS := 34.0
const ATTACK_ANCHOR := 32
const NORMAL_ANCHOR := 24
const SLIDE := &"glissade"
const FIRST := &"attaque_1"
const SECOND := &"attaque_2"
const COMBO := &"combo"
const RUN := &"course"
const IDLE := &"repos"

var speed := 0.0
var facing := 1
var stride := 0.0
var action: StringName
var attack_queued := false
var hit_applied := false
var attack_position := 0.0
var flashes := [0.0, 0.0, 0.0, 0.0]

@onready var player: Node2D = $Joueur
@onready var sprite: AnimatedSprite2D = $Joueur/Sprite
@onready var camera: Camera2D = $Camera2D
@onready var run_frames := sprite.sprite_frames.get_frame_count(RUN)
@onready var combo_frames := sprite.sprite_frames.get_frame_count(COMBO)


func _ready() -> void:
	sprite.animation_finished.connect(_finish_action)
	sprite.play(IDLE)


func _physics_process(delta: float) -> void:
	var direction := _direction()
	var previous_x := player.position.x
	if action.is_empty():
		_run_speed(direction, delta)
	else:
		_action_speed(delta)
	player.position.x = clampf(previous_x + speed * delta, 48, Salle.WIDTH - 48)
	if action.is_empty():
		_run_pose(absf(player.position.x - previous_x))
	_update_sprite_anchor()

	var center := get_viewport_rect().size.x * 0.5
	var camera_goal := clampf(player.position.x + speed * 0.13, center, Salle.WIDTH - center)
	camera.position.x = lerpf(camera.position.x, camera_goal, 1.0 - exp(-10.0 * delta))
	sprite.position.x = roundf(player.position.x - camera.position.x) - (player.position.x - camera.position.x)

	for index in flashes.size():
		flashes[index] = maxf(0.0, flashes[index] - delta)
	queue_redraw()


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_SHIFT:
			if action.is_empty():
				_start_action(SLIDE)
		KEY_J:
			_request_attack()
		_: return
	get_viewport().set_input_as_handled()


func _direction() -> int:
	var left := Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_Q) or Input.is_key_pressed(KEY_A)
	var right := Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D)
	return int(right) - int(left)


func _run_speed(direction: int, delta: float) -> void:
	if direction != 0 and facing != direction:
		_face(direction)
		speed = 0.0
		stride = 0.0
	var rate := RUN_BRAKING if direction == 0 else RUN_ACCELERATION
	speed = move_toward(speed, direction * RUN_SPEED, rate * delta)


func _run_pose(distance: float) -> void:
	if distance < 0.1:
		stride = 0.0
		if sprite.animation != IDLE:
			sprite.play(IDLE)
		return

	sprite.animation = RUN
	stride = fposmod(stride + distance, STRIDE_DISTANCE)
	var frame := (RUN_START_FRAME + int(stride * run_frames / STRIDE_DISTANCE)) % run_frames
	sprite.set_frame_and_progress(frame, 0.0)


func _face(direction: int) -> void:
	facing = direction
	sprite.flip_h = direction < 0


func _update_sprite_anchor() -> void:
	sprite.offset.x = facing * (ATTACK_ANCHOR if sprite.animation == COMBO else NORMAL_ANCHOR)


func _request_attack() -> void:
	match action:
		&"":
			_start_action(FIRST)
		FIRST, SLIDE:
			attack_queued = true


func _start_action(next: StringName) -> void:
	var direction := _direction()
	if direction != 0:
		_face(direction)
	action = next
	attack_queued = false
	hit_applied = false
	if next == SLIDE:
		sprite.play(SLIDE, 1.25)
	else:
		# From rest, begin on the first rising pose instead of replaying the run-up.
		attack_position = 6.0 if absf(speed) < 70.0 else 4.0
		sprite.pause()
		sprite.animation = COMBO
		sprite.set_frame_and_progress(int(attack_position), 0.0)
	_update_sprite_anchor()


func _action_speed(delta: float) -> void:
	if action == SLIDE:
		var phase := (sprite.frame + sprite.frame_progress) / sprite.sprite_frames.get_frame_count(SLIDE)
		speed = facing * lerpf(510.0, 125.0, phase)
		return

	attack_position += delta * ATTACK_FPS
	var frame := int(attack_position)
	# A second press opens the rest of the same strip at the original cut.
	# The current frame and its clock are shared by both parts of the attack.
	if action == FIRST and attack_queued and frame >= COMBO_FRAME:
		action = SECOND
		attack_queued = false
		hit_applied = false
	var end := combo_frames if action == SECOND else SOLO_END_FRAME
	if frame >= end:
		_finish_action()
		return

	sprite.set_frame_and_progress(frame, fposmod(attack_position, 1.0))
	var impact_frame := FIRST_HIT_FRAME if action == FIRST else SECOND_HIT_FRAME
	var surge := maxf(0.0, 1.0 - absf(attack_position - impact_frame) / 4.0)
	var recovery := clampf((float(end) - attack_position) / 5.0, 0.0, 1.0)
	speed = move_toward(speed, facing * (65.0 + 105.0 * surge) * recovery, delta * 1750.0)
	if frame >= impact_frame and not hit_applied:
		_hit_targets(76.0 if action == FIRST else 88.0)
		hit_applied = true


func _finish_action() -> void:
	if action == SLIDE and attack_queued:
		_start_action(FIRST)
		return
	action = &""
	stride = 0.0
	if _direction() == 0:
		speed = 0.0
		sprite.play(IDLE)


func _hit_targets(reach: float) -> void:
	for index in Salle.TARGETS.size():
		var distance := (float(Salle.TARGETS[index]) - player.position.x) * facing
		if distance >= -8.0 and distance <= reach:
			flashes[index] = 0.24


func _draw() -> void:
	for index in Salle.TARGETS.size():
		var x: int = Salle.TARGETS[index]
		var y := Salle.GROUND
		var strength: float = flashes[index]
		var recoil := roundi(strength * 18.0)
		var center := Vector2(x, y - 34 - recoil)
		var rim := Color("#e7ba77") if strength > 0 else Color("#879ca8")
		draw_rect(Rect2(x - 9, y - 2, 18, 2), Color("#697f8d"))
		draw_rect(Rect2(x - 1, y - 27, 2, 25), Color("#5d7484"))
		draw_rect(Rect2(center - Vector2(11, 10), Vector2(22, 20)), rim)
		draw_rect(Rect2(center - Vector2(8, 7), Vector2(16, 14)), Color("#263243"))
		draw_rect(Rect2(center - Vector2(4, 4), Vector2(8, 8)), rim)
		if strength > 0:
			for ray in [Vector2(-1, -0.5), Vector2(1, -0.6), Vector2(0, -1), Vector2(1, 0.45)]:
				var tip: Vector2 = center + ray * (30.0 - strength * 55.0)
				draw_line(tip, tip + ray * 6.0, Color("#ffe4a8"), 2.0)
