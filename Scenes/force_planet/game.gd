extends Area3D

# postaja na planetu; z E odpre mini igro, če je odklenjena
# skupna za planete s 3 postajami: napredek in naslovi (titles) so v autoloadu planeta
@export_file("*.tscn") var minigame_scene_path: String
@export_range(0, 2) var station: int = 0
@onready var station_label = %Label

var player_nearby := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	station_label.visible = false

func _on_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		print_debug(station_label)
		player_nearby = true
		if station_label:
			station_label.visible = true

func _on_body_exited(body: Node3D) -> void:
	if body is CharacterBody3D:
		player_nearby = false
		if station_label:
			station_label.visible = false

func _process(_delta: float) -> void:
	if player_nearby and Input.is_action_just_pressed("interact"):
		get_tree().change_scene_to_file("res://Scenes/force_planet/balloon.tscn")
