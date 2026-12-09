extends Area3D

const GAMES := [
	"res://Scenes/Misc/refraction_game/refraction_game.tscn",
	"res://Scenes/Misc/convex_lens_game/convex_lens_game.tscn",
	"res://Scenes/Misc/concave_lens_game/concave_lens_game.tscn",
]

var player_nearby := false
var opening := false

@onready var prompt: Label3D = $Label3D

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	prompt.visible = false
	_update_prompt()

func _on_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		player_nearby = true
		_update_prompt()

func _on_body_exited(body: Node3D) -> void:
	if body is CharacterBody3D:
		player_nearby = false
		prompt.visible = false

func _update_prompt() -> void:
	var next := LightGameProgress.next_game()
	prompt.text = "E: ZAKLJUČI PLANET" if next == -1 else "E: " + LightGameProgress.TITLES[next]
	prompt.visible = player_nearby

func _input(event: InputEvent) -> void:
	if not event.is_action_pressed("interact") or not player_nearby or opening:
		return
	opening = true
	var next := LightGameProgress.next_game()
	if next == -1:
		GameState.finish_planet("ulomki", 0)
	else:
		get_tree().change_scene_to_file(GAMES[next])
