extends Area2D

enum Phase { ENTRANCE, PHASE_1, PHASE_2, PHASE_3, DEFEATED }

@export var explosion_scene: PackedScene
@export var max_health: int = 50
@export var enemy_laser_scene: PackedScene
var _health: int
var _current_phase: Phase = Phase.ENTRANCE
var _fire_timer: float = 0.0
var _move_direction: int = 1


signal health_changed(current: int, max: int)

func _ready() -> void:
	_health = max_health
	add_to_group("enemies")
	_enter_entrance()

func _physics_process(delta: float) -> void:
	match _current_phase:
		Phase.ENTRANCE:
			_process_entrance(delta)
		Phase.PHASE_1:
			_process_phase_1(delta)
		Phase.PHASE_2:
			_process_phase_2(delta)
		Phase.PHASE_3:
			_process_phase_3(delta)

# --- ENTRANCE: baja hasta su posición de combate ---
func _enter_entrance() -> void:
	_current_phase = Phase.ENTRANCE

func _process_entrance(delta: float) -> void:
	position.y += 100 * delta
	if position.y >= 150:
		_current_phase = Phase.PHASE_1

# --- PHASE 1 (100%-66% vida) ---
func _process_phase_1(delta: float) -> void:
	_move_horizontal(delta, 100.0)
	_fire_timer += delta
	if _fire_timer >= 1.2:
		_fire_timer = 0.0
		_fire_single()

# --- PHASE 2 (66%-33% vida)---
func _process_phase_2(delta: float) -> void:
	_move_horizontal(delta, 180.0)
	_fire_timer += delta
	if _fire_timer >= 0.8:
		_fire_timer = 0.0
		_fire_triple()

# --- PHASE 3 (33%-0% vida) ---
func _process_phase_3(delta: float) -> void:
	_move_horizontal(delta, 200.0)
	_fire_timer += delta
	if _fire_timer >= 0.6:
		_fire_timer = 0.0
		_fire_triple()

func _move_horizontal(delta: float, speed: float) -> void:
	position.x += _move_direction * speed * delta
	var screen_width := get_viewport_rect().size.x
	if position.x > screen_width - 60 or position.x < 60:
		_move_direction *= -1

func _fire_single() -> void:
	_spawn_laser($Muzzle2.global_position)

func _fire_triple() -> void:
	_spawn_laser($Muzzle1.global_position)
	_spawn_laser($Muzzle2.global_position)
	_spawn_laser($Muzzle3.global_position)

func _spawn_laser(pos: Vector2) -> void:
	var laser := enemy_laser_scene.instantiate()
	laser.global_position = pos
	get_tree().current_scene.add_child(laser)

func hit() -> void:
	if _current_phase == Phase.DEFEATED:
		return
	_health -= 1
	health_changed.emit(_health, max_health)
	_check_phase_transition()
	if _health <= 0:
		_defeat()

func _check_phase_transition() -> void:
	var health_percent := float(_health) / float(max_health)
	if health_percent <= 0.33 and _current_phase != Phase.PHASE_3:
		_current_phase = Phase.PHASE_3
	elif health_percent <= 0.66 and _current_phase == Phase.PHASE_1:
		_current_phase = Phase.PHASE_2

func _defeat() -> void:
	_current_phase = Phase.DEFEATED
	GameState.add_score(1000)

	var explosion := explosion_scene.instantiate()
	explosion.global_position = global_position
	get_tree().current_scene.add_child(explosion)
	queue_free()
