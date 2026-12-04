extends Node
var phase = 0
var can_break_rock = false
var _last_phase: int = -999  # sentinel, won't match a real phase
var phases_visited: Array[int] = [1, 2, 3, 4, 5, 10, 20, 30, 40, 50]
func _process(_delta):
	if phase != _last_phase:
		_last_phase = phase
		phases_visited.append(phase)
		if [10, 20, 30, 40].all(func(p): return phases_visited.has(p)):
			phases_visited.append(99)
