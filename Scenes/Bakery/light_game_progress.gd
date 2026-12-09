extends Node

const TITLES: Array[String] = ["LOM SVETLOBE", "ZBIRALNA LEČA", "RAZPRŠILNA LEČA"]
var completed: Array[bool] = [false, false, false]
var intro_shown := false
var outro_shown := false

func next_game() -> int:
	return completed.find(false)

func all_completed() -> bool:
	return next_game() == -1

func reset() -> void:
	completed = [false, false, false]
	intro_shown = false
	outro_shown = false
