extends Control

func _ready() -> void:
	GameState.save_score(GameState.score)
	$FinalScoreLabel.text = "Puntaje: %d" % GameState.score
	_display_high_scores()
	$RetryButton.pressed.connect(_on_retry_pressed)
	$MenuButton.pressed.connect(_on_menu_pressed)

func _display_high_scores() -> void:
	var scores := GameState.load_scores()
	var text := "Mejores puntajes:\n"
	for i in range(scores.size()):
		text += "%d. %d\n" % [i + 1, scores[i]]
	$HighScoresLabel.text = text

func _on_retry_pressed() -> void:
	GameState.reset()
	get_tree().change_scene_to_file("res://scenes/main/Main.tscn")

func _on_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/MainMenu.tscn")
