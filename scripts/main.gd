extends Node2D

@export var enemy_scene: PackedScene
@export var boss_scene: PackedScene

var _enemies_per_wave: int = 5
var _enemies_spawned: int = 0
var _enemies_alive: int = 0
var _spawn_interval: float = 1.0
var _base_speed: float = 150.0
var _game_over: bool = false

const BOSS_EVERY_N_WAVES := 5

func _ready() -> void:
	GameState.game_over.connect(_on_game_over)
	$MusicPlayer.play()
	$PauseMenuLayer/Control/ContinueButton.pressed.connect(_on_continue_pressed)
	$PauseMenuLayer/Control/RestartButton.pressed.connect(_on_restart_pressed)
	$PauseMenuLayer/Control/MenuButton.pressed.connect(_on_menu_pressed)
	_start_wave()

func _on_game_over() -> void:
	_game_over = true
	get_tree().change_scene_to_file("res://scenes/ui/GameOverScreen.tscn")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):  # tecla Escape por defecto
		_toggle_pause()


func _toggle_pause() -> void:
	get_tree().paused = not get_tree().paused
	$PauseMenuLayer.visible = get_tree().paused
	
	
func _on_continue_pressed() -> void:
	_toggle_pause()


func _on_restart_pressed() -> void:
	get_tree().paused = false
	GameState.reset()
	get_tree().reload_current_scene()

func _on_menu_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/ui/MainMenu.tscn")

func _start_wave() -> void:
	_enemies_spawned = 0
	_enemies_alive = 0
	# Dificultad progresiva: más enemigos y más rápido con cada oleada
	_enemies_per_wave = 5 + (GameState.current_wave - 1) * 2
	_spawn_interval = max(0.3, 1.0 - (GameState.current_wave - 1) * 0.05)
	_spawn_next_enemy()

func _spawn_next_enemy() -> void:
	if _game_over:
		return
	if _enemies_spawned >= _enemies_per_wave:
		return

	_spawn_enemy()
	_enemies_spawned += 1

	await get_tree().create_timer(_spawn_interval).timeout
	if _game_over:  # puede haber pasado durante el await
		return
	_spawn_next_enemy()

func _spawn_enemy() -> void:
	var enemy := enemy_scene.instantiate()
	var screen_width := get_viewport_rect().size.x
	enemy.position = Vector2(randf_range(32, screen_width - 32), -32)
	enemy.pattern = [enemy.Pattern.STRAIGHT, enemy.Pattern.ZIGZAG, enemy.Pattern.SINE].pick_random()
	enemy.speed = _base_speed + (GameState.current_wave - 1) * 15
	enemy.tree_exited.connect(_on_enemy_removed)
	add_child(enemy)
	_enemies_alive += 1

func _on_enemy_removed() -> void:
	if _game_over:
		return
	_enemies_alive -= 1
	if _enemies_alive <= 0 and _enemies_spawned >= _enemies_per_wave:
		_on_wave_cleared()


func _on_wave_cleared() -> void:
	if _game_over:
		return
	GameState.next_wave()
	await get_tree().create_timer(2.0).timeout
	if _game_over:  # revisar de nuevo por si el game over pasó DURANTE el await
		return
	if GameState.current_wave % BOSS_EVERY_N_WAVES == 0:
		_spawn_boss()
	else:
		_start_wave()
func _spawn_boss() -> void:
	var boss := boss_scene.instantiate()
	boss.global_position = Vector2(get_viewport_rect().size.x / 2, -100)
	boss.tree_exited.connect(_on_boss_defeated)
	boss.health_changed.connect($HUD._on_boss_health_changed)  # necesitas exponer esta func en hud.gd
	$HUD.show_boss_bar()
	add_child(boss)

func _on_boss_defeated() -> void:
	if _game_over:
		return
	_start_wave()
