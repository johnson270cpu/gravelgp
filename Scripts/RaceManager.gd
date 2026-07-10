extends Node

var all_cars: Array[Node] = []
var player_car: Node
var update_timer = 0.0

var car_laps: Dictionary = {}
var car_progress: Dictionary = {}
var car_can_lap: Dictionary = {}  # Cooldown to prevent multiple lap triggers
var player_position = 1
var race_timer = 0.0
var race_active = true

func _ready() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	_find_all_cars()

func _find_all_cars():
	all_cars.clear()
	
	for car in get_tree().get_nodes_in_group("race_cars"):
		all_cars.append(car)
		car_laps[car] = 1
		car_progress[car] = car.get_progress()
		car_can_lap[car] = true  # Can lap initially
		
		if car.is_in_group("player"):
			player_car = car
	
	if player_car:
		EventBus.lap_updated.emit(1, 3)
	
	_update_positions()

func _update_positions():
	if all_cars.is_empty():
		return
	
	# Get current progress and detect lap crossing
	for car in all_cars:
		var current_progress = car.get_progress()
		var previous_progress = car_progress.get(car, current_progress)
		var path_length = car.get_path_length()
		
		# Detect lap crossing using strict threshold
		var crossed_finish_line = false
		
		# Only trigger when progress jumps from near end to near start
		if car_can_lap[car] and previous_progress > path_length * 0.95 and current_progress < path_length * 0.05:
			crossed_finish_line = true
			car_can_lap[car] = false  # Prevent multiple triggers
		
		# Reset cooldown when car is away from finish line
		if not car_can_lap[car] and current_progress > path_length * 0.1 and current_progress < path_length * 0.9:
			car_can_lap[car] = true
		
		if crossed_finish_line:
			car_laps[car] = car_laps.get(car, 1) + 1
			
			if car == player_car:
				var current_lap = car_laps[car]
				var total_laps = 3
				print("Player completed lap ", car_laps[car])
				EventBus.lap_updated.emit(current_lap, total_laps)
				
				if current_lap > total_laps:
					_end_race()
				
				
		
		car_progress[car] = current_progress
		
	
	
	
	# Calculate race positions
	var race_position = []
	for car in all_cars:
		var current_lap = car_laps.get(car, 1)
		var current_prog = car_progress.get(car, 0.0)
		var path_len = car.get_path_length()
		var race_value = (current_lap - 1) * path_len + current_prog
		race_position.append({"car": car, "value": race_value})
	
	race_position.sort_custom(func(a, b): return a.value > b.value)
	

	for i in range(race_position.size()):
		if race_position[i].car == player_car:
			player_position = i + 1
			break
	
	EventBus.position_updated.emit(player_position, all_cars.size())


func _end_race():
	race_active = false
	for car in all_cars:
		car.engine_force = 0
		car.brake = 1000
		car.steering = 0
		car.linear_velocity = Vector3.ZERO
	EventBus.race_ended.emit()

func _physics_process(delta: float) -> void:
	if not race_active:
		return
	
	if race_active:
		race_timer += delta
	EventBus.time_updated.emit(race_timer)
	
	
	update_timer += delta
	
	if update_timer > 0.3:
		update_timer = 0
		_update_positions()
