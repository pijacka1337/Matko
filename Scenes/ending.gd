extends Control

@onready var play_again_button = $Center/VBox/PlayAgainButton

const Story := preload("res://Scripts/Polish/story.gd")

func _ready() -> void:
	play_again_button.pressed.connect(_on_play_again)
	# Besedilo zgodbe (Vesoljska akademija Orion) – nastavimo v kodi, scena ostane enaka
	var title := get_node_or_null("Center/VBox/TitleLabel") as Label
	if title != null:
		title.text = Story.ENDING_TITLE
	var text := get_node_or_null("Center/VBox/TextLabel") as Label
	if text != null:
		text.text = Story.ending_text()

func _on_play_again() -> void:
	GameState.start_game()
