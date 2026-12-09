extends Node

# The two energy stations keep their state when a minigame reloads the hub.
var titles: Array[String] = ["KLANEC", "VZMET"]
var completed: Array[bool] = [false, false]
var mistakes: int = 0
var intro_shown := false
var outro_shown := false

func all_completed() -> bool:
	return not completed.has(false)

func is_unlocked(station: int) -> bool:
	return station == 0 or completed[station - 1]

func reset() -> void:
	completed = [false, false]
	mistakes = 0
	intro_shown = false
	outro_shown = false
