extends Node
var phase = 0
var can_break_rock = false
var phases_visited: Array[int] = []
var _last_phase: int = -999  # sentinel, won't match a real phase

func _process(_delta):
	if phase != _last_phase:
		_last_phase = phase
		phases_visited.append(phase)
