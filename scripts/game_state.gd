extends Node

signal score_changed(new_score: int)
signal lives_changed(new_lives: int)
signal energy_changed(new_energy: float)
signal game_over
signal wave_changed(new_wave: int)
var current_wave: int = 1
var score: int = 0
var lives: int = 3
var max_energy: float = 100.0
var energy: float = 100.0
const SAVE_PATH := "user://high_scores.json"
const MAX_SCORES := 5

func save_score(new_score: int) -> void:
	var scores := load_scores()
	scores.append(new_score)
	scores.sort()
	scores.reverse()
	scores = scores.slice(0, MAX_SCORES)
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	file.store_string(JSON.stringify(scores))
	file.close()

func load_scores() -> Array:
	if not FileAccess.file_exists(SAVE_PATH):
		return []
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	var content := file.get_as_text()
	file.close()
	var result = JSON.parse_string(content)
	return result if result is Array else []

func add_score(amount: int) -> void:
	score += amount
	score_changed.emit(score)

func lose_life() -> void:
	lives -= 1
	lives_changed.emit(lives)
	if lives <= 0:
		game_over.emit()

func change_energy(amount: float) -> void:
	energy = clamp(energy + amount, 0.0, max_energy)
	energy_changed.emit(energy)

func reset() -> void:
	score = 0
	current_wave = 1
	lives = 3
	energy = max_energy
	score_changed.emit(score)
	lives_changed.emit(lives)
	energy_changed.emit(energy)
	
func next_wave() -> void:
	current_wave += 1
	wave_changed.emit(current_wave)
