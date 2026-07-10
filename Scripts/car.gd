extends VehicleBody3D
@export var engine_power = 600.0
@export var steering_angle = 0.8
@export var handbrake_strength = 300.0

@export var smoke_scene: PackedScene
@onready var blw: MeshInstance3D = $Bl/BLW
@onready var brw: MeshInstance3D = $Br/BRW

@export var race_path: Path3D

var path_length = 0.0





# Gear system
var current_gear: int = 1
var max_gear: int = 4
var shift_timer: float = 0.0

# Drifting variables
var is_drifting = false
var drift_factor = 0.0
var normal_friction: float
var drifting_friction = 1.0


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	add_to_group("race_cars")
	add_to_group("player")
	make_smoke()
	#normal_friction = get_rear_friction()
	if race_path and race_path.curve:
		path_length = race_path.curve.get_baked_length()
		

func get_path_length() -> float:
	return path_length
	
	


func make_smoke():
	var tires = [blw, brw]
	for tire in tires:
		var smoke = smoke_scene.instantiate()
		var rand_offset = Vector3(randf_range(-0.3,0.3),randf_range(0,0.2),randf_range(-0.4,0.5))
		get_tree().root.add_child(smoke)
		smoke.global_position = tire.global_position + rand_offset

		
		var tween = create_tween()
		tween.set_parallel(true)
		tween.tween_property(smoke, "scale", Vector3(1.5, 1.5, 1.0), 0.5)
		tween.tween_property(smoke, "modulate:a", 0.0, 0.5 )
		
		await get_tree().create_timer(0.8).timeout
		smoke.queue_free()

func get_progress() -> float:
	if race_path and race_path.curve:
		return race_path.curve.get_closest_offset(global_position)
	return 0.0


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	if not RaceManager.race_active:
		engine_force = 0
		brake = 1000
		steering = 0
		return
	
	
	if linear_velocity.length() > 50:
		make_smoke()
	steering = Input.get_axis("ui_right", "ui_left") * steering_angle
	
	var throttle = Input.get_axis("ui_up", "ui_down")
	
	
	var current_speed = linear_velocity.length() * 3.6
	EventBus.set_speed(int(current_speed))
	

		
	var gear_multiplier = 0.0
	match  current_gear:
		1:gear_multiplier = 0.6
		2:gear_multiplier = 0.8
		3:gear_multiplier = 1.0
		4:gear_multiplier = 0.9
		
	engine_force = throttle * engine_power * gear_multiplier
	
	if current_gear < max_gear and linear_velocity.length() > (current_gear * 8.0):
		shift_up()
	
	if current_gear > 1 and linear_velocity.length() < (current_gear * 4.0):
		shift_down()
		
	if Input.is_action_pressed("ui_accept"):
		var braking = handbrake_strength * delta
		brake += braking
		if linear_velocity.length() >= 10:
			is_drifting = true
	else:
		brake = 0.0
		is_drifting = false
		
	#update_drift(delta)
	
	if shift_timer > 0:
		shift_timer -= delta
		
		if shift_timer > 0.1:
			engine_force += 50.0

func shift_up():
	current_gear += 1
	shift_timer = 5.0
	
func shift_down():
	current_gear -= 1
	shift_timer = 1.5
	




func update_drift(delta):
	if is_drifting:
		drift_factor = min(drift_factor + delta * 3.0, 1.0)
		set_rear_friction(drifting_friction)
		
		var turn_direction = sign(steering)
		if turn_direction != 0:
			rotate_y(steering * drift_factor * delta * 1.5)
		else:
			drift_factor = max(drift_factor - delta * 4.0, 0.0)
			
			if drift_factor == 0:
				set_rear_friction(normal_friction)
				

func get_rear_friction() -> float:
	
	for child in get_children():
		if child is VehicleWheel3D and not child.use_as_steering:
			return child.wheel_friction_slip
	return 4.0
	
func set_rear_friction(value: float):
	for child in get_children():
		if child is VehicleWheel3D and not child.use_as_steering:
			child.wheel_friction_slip = value
