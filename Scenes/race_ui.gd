extends Control

@onready var speed_label: Label = $MarginContainer/VBoxContainer/BottomBar/SpeedLabel
@onready var position_label: Label = $MarginContainer/VBoxContainer/TopBar/VBoxContainer/PositionLabel
@onready var lap_label: Label = $MarginContainer/VBoxContainer/TopBar/VBoxContainer/LapLabel
@onready var timer_label: Label = $MarginContainer/VBoxContainer/TopBar/TimerLabel


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	EventBus.speed_updated.connect(_on_speed_updated)
	EventBus.position_updated.connect(_on_position_updated)
	EventBus.lap_updated.connect(_on_lap_updated)
	EventBus.time_updated.connect(_on_time_updated)
	

func _on_speed_updated(speed: int):
	if speed <= 20:
		speed_label.modulate = Color.RED
	elif  speed <= 100:
		speed_label.modulate = Color.YELLOW
	else:
		speed_label.modulate = Color.GREEN
	speed_label.text = str(speed) + " KM/H"
	
func _on_position_updated(playerpos: int, total: int):
	position_label.text = "POSITION: " + str(playerpos) + "/" + str(total)
	
func _on_lap_updated(current: int, total: int):
	lap_label.text = "LAP: " + str(current) + "/" + str(total)
	

func _on_time_updated(seconds: float):
	var total_secs = int(seconds)
	var minutes = total_secs / 60
	var remaining_secs = total_secs % 60
	var milliseconds = int((seconds - total_secs) * 100)
	timer_label.text = str(minutes).pad_zeros(2) + ":" + str(remaining_secs).pad_zeros(2) + "." + str(milliseconds).pad_zeros(2)
