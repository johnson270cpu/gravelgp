extends Node

var engine_player: AudioStreamPlayer
var max_speed := 250.0  # Max speed in km/h

func _ready():
	engine_player = AudioStreamPlayer.new()
	add_child(engine_player)
	
	var sound_path = "res://Assets/Sounds/EngSound.ogg"
	if ResourceLoader.exists(sound_path):
		engine_player.stream = load(sound_path)
		engine_player.pitch_scale = 0.8
		engine_player.play()
		print("Engine sound loaded")
	else:
		print("Engine sound not found at: ", sound_path)
	
	EventBus.speed_updated.connect(_on_speed_updated)

func _on_speed_updated(speed: int):
	var pitch_min := 0.8
	var pitch_max := 3.0
	var target_pitch = clamp(pitch_min + (speed / max_speed) * (pitch_max - pitch_min), pitch_min, pitch_max)
	engine_player.pitch_scale = lerp(engine_player.pitch_scale, target_pitch, 0.1)  # Simple lerp factor
