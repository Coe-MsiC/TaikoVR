# Cookie.gd
# MIT Licence
extends Control

@export var bpm: float = 170.0
@export var start_offset: float = 0.40
@export var pulse_scale: Vector2 = Vector2(1.2, 1.2)
@export var grow_ratio: float = 0.2 # 20% growing 80% shrinking

@export var music_player: AudioStreamPlayer

var is_hovered := false
var seconds_per_beat: float
var last_beat: int = -1
const PULSE_SFX = preload("res://resources/sfx/pulse3.wav")

func _ready() -> void:
	pivot_offset = size / 2.0
	seconds_per_beat = 60.0 / bpm
	
	$PulsePlayer.stream = PULSE_SFX
	
	#########
	# HOVER #
	#########
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)

func _process(_delta: float) -> void:
	# Do nothing if no music is assigned or playing
	if not music_player or not music_player.playing:
		return
	
	# Get exact song time minus your offset
	var song_time: float = music_player.get_playback_position() + AudioServer.get_time_since_last_mix() - start_offset
	
	# Wait for the start_offset
	if song_time < 0.0:
		return
	
	# Calculate which beat we are currently on
	var current_beat: int = int(floor(song_time / seconds_per_beat))
	
	if current_beat > last_beat:
		last_beat = current_beat
		do_pulse()

func do_pulse() -> void:
	_play_pulse_sound()
	
	# Calculate grow/shrink times
	var grow_time: float = seconds_per_beat * grow_ratio
	var shrink_time: float = seconds_per_beat * (1.0 - grow_ratio)
	
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_OUT)
	
	# Grow on the beat
	tween.tween_property(self, "scale", pulse_scale, grow_time)
	# Shrink back
	tween.tween_property(self, "scale", Vector2.ONE, shrink_time)

func _on_mouse_entered() -> void:
	is_hovered = true

func _on_mouse_exited() -> void:
	is_hovered = false

func _play_pulse_sound() -> void:
	if is_hovered:
		$PulsePlayer.play()
