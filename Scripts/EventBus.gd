extends Node

signal speed_updated(speed: int)
signal  position_updated(position: int, total: int)
signal lap_updated(current: int, total: int)
signal time_updated(seconds: float)
signal race_ended()



var car_speed = 0.0

func set_speed(value: int):
	car_speed = value
	speed_updated.emit(value)
