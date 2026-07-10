extends Control
@onready var circle_progress: TextureProgressBar = $CircleProgress
@onready var p_label: Label = $CircleProgress/PLabel



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	circle_progress.value = 100
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_pressed("ui_accept"): 
		circle_progress.value -= 120.0 * delta
	else:
		circle_progress.value += 120.0 * delta

	p_label.text = str(int(circle_progress.value)) + "%"
