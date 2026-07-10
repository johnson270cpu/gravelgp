extends VehicleBody3D
class_name AICar

# Vehicle settings
@export var max_engine_force := -600.0
@export var max_brake_force := 80.0
@export var max_steering := 0.8
@export var steering_speed := 4.0

# AI settings
@export var target_speed := 80.0
@export var lookahead_distance := 15.0
@export var path_offset := 3.0  # Max random offset from path (left/right)

# Path following
@export var race_path: Path3D

var path_length := 0.0
var current_progress := 0.0
var steer_target := 0.0
var random_offset := 0.0
var offset_direction := 1.0

func _ready():
	add_to_group("race_cars")
	if race_path and race_path.curve:
		path_length = race_path.curve.get_baked_length()
	
	# Generate random unique offset for this AI car
	random_offset = randf_range(-path_offset, path_offset)
	
	# Random direction change interval (optional)
	offset_direction = 1.0 if randf() > 0.5 else -1.0
	
func get_path_length() -> float:
	return path_length
	
	

func get_progress() -> float:
	if race_path and race_path.curve:
		return race_path.curve.get_closest_offset(global_position)
	return 0.0

func _physics_process(delta: float):
	if not RaceManager.race_active:
		engine_force = 0
		brake = 1000
		steering = 0
		return
	
	
	
	
	if not race_path or not race_path.curve:
		engine_force = max_engine_force
		return
	
	# Get nearest point on path
	current_progress = race_path.curve.get_closest_offset(global_position)
	
	# Look ahead on the path
	var lookahead_progress = current_progress + lookahead_distance
	if lookahead_progress > path_length:
		lookahead_progress = path_length
	
	# Get target point on path
	var target_point = race_path.curve.sample_baked(lookahead_progress)
	
	# Apply random offset perpendicular to path direction
	var path_direction = _get_path_direction(lookahead_progress)
	var perpendicular = Vector3(-path_direction.z, 0, path_direction.x).normalized()
	target_point += perpendicular * random_offset
	
	# Calculate steering angle
	var to_target = (target_point - global_position).normalized()
	var forward = -global_transform.basis.z
	var angle = forward.signed_angle_to(to_target, Vector3.UP)
	
	# Smooth steering
	steer_target = clamp(angle * 2.5, -max_steering, max_steering)
	steering = move_toward(steering, steer_target, steering_speed * delta)
	
	# Speed control based on turn sharpness
	var turn_sharpness = abs(angle)
	var current_target_speed = target_speed * (1.0 - turn_sharpness * 0.3)
	current_target_speed = max(current_target_speed, 8.0)
	
	# Control engine and brake
	var current_speed = linear_velocity.length()
	if current_speed < current_target_speed:
		engine_force = max_engine_force
		brake = 0.0
	else:
		engine_force = 0.0
		brake = max_brake_force
		
	if Input.is_action_just_pressed("restart"):
		get_tree().reload_current_scene()

func _get_path_direction(progress: float) -> Vector3:
	# Get direction of path at a given progress
	var current_point = race_path.curve.sample_baked(progress)
	var ahead_progress = min(progress + 1.0, path_length)
	var ahead_point = race_path.curve.sample_baked(ahead_progress)
	return (ahead_point - current_point).normalized()
