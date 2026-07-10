extends PanelContainer

@onready var position_label: Label = $VBoxContainer/PositionLabel
@onready var time_label: Label = $VBoxContainer/TimeLabel
@onready var restart_btn: Button = $VBoxContainer/RestartBtn


var final_position := 1
var final_time := 0.0

func _ready():
	hide()
	restart_btn.pressed.connect(_on_restart_pressed)
	EventBus.race_ended.connect(_show_results)

func _show_results():
	# Get final position and time from RaceController
	final_position = RaceManager.player_position
	final_time = RaceManager.race_timer
	
	# Update labels
	var suffix = "th"
	if final_position == 1: suffix = "st"
	elif final_position == 2: suffix = "nd"
	elif final_position == 3: suffix = "rd"
	position_label.text = str(final_position) + suffix
	
	var mins = int(final_time) / 60
	var secs = int(final_time) % 60
	var millis = int((final_time - int(final_time)) * 100)
	time_label.text = "Total Time: " + str(mins).pad_zeros(2) + ":" + str(secs).pad_zeros(2) + "." + str(millis).pad_zeros(2)
	
	show()

func _on_restart_pressed():
	get_tree().reload_current_scene()
