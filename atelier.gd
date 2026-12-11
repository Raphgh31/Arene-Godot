extends Node2D

const ANIMATIONS: Array[StringName] = [&"course", &"attaque_1", &"attaque_2", &"glissade", &"repos"]
const TITLES: Array[String] = ["Course", "Attaque 1", "Attaque 2", "Glissade", "Repos"]

@onready var sprite: AnimatedSprite2D = $Personnage
@onready var status: Label = %Etat


func _ready() -> void:
	for index in ANIMATIONS.size():
		var button := Button.new()
		button.text = "%d  %s" % [index + 1, TITLES[index]]
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(_play.bind(index))
		%Commandes.add_child(button)

	var arena := Button.new()
	arena.text = "Arène"
	arena.focus_mode = Control.FOCUS_NONE
	arena.pressed.connect(get_tree().change_scene_to_file.bind("res://arene.tscn"))
	%Commandes.add_child(arena)

	sprite.animation_finished.connect(_play.bind(0))
	sprite.frame_changed.connect(_refresh_status)
	_play(0)


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return

	match event.keycode:
		KEY_1, KEY_KP_1: _play(0)
		KEY_2, KEY_KP_2: _play(1)
		KEY_3, KEY_KP_3: _play(2)
		KEY_4, KEY_KP_4: _play(3)
		KEY_5, KEY_KP_5: _play(4)
		KEY_SPACE:
			if sprite.is_playing():
				sprite.pause()
			else:
				sprite.play()
			_refresh_status()
		KEY_LEFT, KEY_RIGHT:
			sprite.pause()
			var count := sprite.sprite_frames.get_frame_count(sprite.animation)
			var direction := 1 if event.keycode == KEY_RIGHT else -1
			sprite.set_frame_and_progress(posmod(sprite.frame + direction, count), 0.0)
			_refresh_status()
		_: return

	get_viewport().set_input_as_handled()


func _play(index: int) -> void:
	sprite.stop()
	sprite.play(ANIMATIONS[index])
	var texture := sprite.sprite_frames.get_frame_texture(sprite.animation, 0)
	sprite.offset.x = (texture.get_width() - 176.0) * 0.5
	_refresh_status()


func _refresh_status() -> void:
	var index := ANIMATIONS.find(sprite.animation)
	if index < 0:
		return

	var count := sprite.sprite_frames.get_frame_count(sprite.animation)
	var playback := "Lecture" if sprite.is_playing() else "Pause"
	status.text = "%s   ·   %s   ·   Image %02d/%02d" % [TITLES[index], playback, sprite.frame + 1, count]

