extends CanvasLayer

func _ready() -> void:
	GameState.score_changed.connect(_on_score_changed)
	GameState.lives_changed.connect(_on_lives_changed)
	GameState.energy_changed.connect(_on_energy_changed)
	GameState.wave_changed.connect(_on_wave_changed)
	GameState.game_over.connect(_on_game_over)

	_on_score_changed(GameState.score)
	_on_lives_changed(GameState.lives)
	_on_energy_changed(GameState.energy)
	_on_wave_changed(GameState.current_wave)

func _on_wave_changed(new_wave: int) -> void:
	$WaveLabel.text = "Oleada: %d" % new_wave
	
func _on_score_changed(new_score: int) -> void:
	$ScoreLabel.text = "Puntos: %d" % new_score

func _on_lives_changed(new_lives: int) -> void:
	for child in $LivesContainer.get_children():
		child.queue_free()
	for i in range(new_lives):
		var icon := TextureRect.new()
		icon.texture = load("res://assets/PNG/UI/playerLife1_blue.png")
		icon.custom_minimum_size = Vector2(24, 24)
		$LivesContainer.add_child(icon)

func show_boss_bar() -> void:
	$BossHealthBar.visible = true
	$BossHealthBar.max_value = 1

func _on_boss_health_changed(current: int, max: int) -> void:
	$BossHealthBar.max_value = max
	$BossHealthBar.value = current
	if current <= 0:
		$BossHealthBar.visible = false

func _on_energy_changed(new_energy: float) -> void:
	$EnergyBar.value = new_energy

func _on_game_over() -> void:
	print("GAME OVER")
