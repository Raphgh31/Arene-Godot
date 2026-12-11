extends Node2D

const GROUND := 203
const RUN_SPEED := 155.0
const ACTIONS := {
	&"glissade": [0.0, -1, 0],
	&"attaque_1": [42.0, 15, 70],
	&"attaque_2": [55.0, 5, 85],
}
const TARGETS := [73, 247, 350]

var speed := 0.0
var facing := 1
var touch_direction := 0
var action: StringName
var hit_applied := false
var hit_count := 0
var flashes := [0.0, 0.0, 0.0]
@onready var player: Node2D = $Joueur
@onready var sprite: AnimatedSprite2D = $Joueur/Sprite
@onready var score: Label = %Score


func _ready() -> void:
	sprite.animation_finished.connect(_finish_action)
	%Gauche.button_down.connect(_touch.bind(-1))
	%Droite.button_down.connect(_touch.bind(1))
	%Gauche.button_up.connect(_release.bind(-1))
	%Droite.button_up.connect(_release.bind(1))
	%Glissade.pressed.connect(_start_action.bind(&"glissade"))
	%Attaque1.pressed.connect(_start_action.bind(&"attaque_1"))
	%Attaque2.pressed.connect(_start_action.bind(&"attaque_2"))
	%Atelier.pressed.connect(get_tree().change_scene_to_file.bind("res://atelier.tscn"))
	_update_score()


func _physics_process(delta: float) -> void:
	for index in flashes.size():
		flashes[index] = maxf(0.0, flashes[index] - delta)
	if action.is_empty():
		var direction := _direction()
		if direction != 0:
			_face(direction)
		speed = move_toward(speed, direction * RUN_SPEED, 1150.0 * delta)
		if absf(speed) > 10:
			if not sprite.is_playing():
				sprite.play(&"course")
		else:
			sprite.pause()
			sprite.set_frame_and_progress(13, 0.0)
	else:
		var parameters: Array = ACTIONS[action]
		if action == &"glissade":
			var progress := float(sprite.frame) / sprite.sprite_frames.get_frame_count(action)
			speed = facing * lerpf(265.0, 42.0, progress)
		else:
			speed = facing * float(parameters[0])
			if not hit_applied and sprite.frame >= int(parameters[1]):
				_hit_targets(int(parameters[2]))
				hit_applied = true
	player.position.x = clampf(player.position.x + speed * delta, 30, 396)
	sprite.position.x = roundf(player.position.x) - player.position.x
	queue_redraw()


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_SHIFT: _start_action(&"glissade")
		KEY_J: _start_action(&"attaque_1")
		KEY_K: _start_action(&"attaque_2")
		_: return
	get_viewport().set_input_as_handled()


func _direction() -> int:
	var left := Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_Q) or Input.is_key_pressed(KEY_A)
	var right := Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D)
	return clampi(int(right) - int(left) + touch_direction, -1, 1)


func _touch(direction: int) -> void:
	touch_direction = direction


func _release(direction: int) -> void:
	if touch_direction == direction:
		touch_direction = 0


func _face(direction: int) -> void:
	facing = direction
	sprite.flip_h = direction < 0
	sprite.offset.x = 24 * direction


func _start_action(next: StringName) -> void:
	if not action.is_empty():
		return
	var direction := _direction()
	if direction != 0:
		_face(direction)
	action = next
	hit_applied = false
	sprite.stop()
	sprite.play(action)


func _finish_action() -> void:
	action = &""
	sprite.play(&"course")


func _hit_targets(reach: int) -> void:
	for index in TARGETS.size():
		var distance: float = (TARGETS[index] - player.position.x) * facing
		if distance >= -5 and distance <= reach:
			flashes[index] = 0.22
			hit_count += 1
	_update_score()


func _update_score() -> void:
	score.text = "%02d  ·  Touches" % hit_count


func _draw() -> void:
	draw_rect(Rect2(0, 0, 426, 290), Color("#1c2232"))
	draw_rect(Rect2(0, 108, 426, GROUND - 108), Color("#232b3e"))
	draw_rect(Rect2(0, GROUND, 426, 87), Color("#171d29"))
	draw_rect(Rect2(0, GROUND, 426, 1), Color("#65718b"))
	for x in range(12, 426, 25):
		draw_rect(Rect2(x, 109, 1, GROUND - 110), Color("#2e394e"))
		draw_rect(Rect2(x + 4, GROUND + 8, 12, 1), Color("#303b50"))
	for index in TARGETS.size():
		var x: int = TARGETS[index]
		var lit: bool = flashes[index] > 0.0
		draw_rect(Rect2(x - 7, GROUND - 2, 14, 2), Color("#7d88a1"))
		draw_rect(Rect2(x - 1, GROUND - 26, 2, 24), Color("#7d88a1"))
		draw_rect(Rect2(x - 8, GROUND - 39, 16, 16), Color("#f9d174") if lit else Color("#8995b0"))
		draw_rect(Rect2(x - 5, GROUND - 36, 10, 10), Color("#262f47"))
		draw_rect(Rect2(x - 2, GROUND - 33, 4, 4), Color("#ffe39c") if lit else Color("#bfcae0"))

