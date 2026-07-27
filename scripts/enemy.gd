extends Area2D

enum Pattern { STRAIGHT, ZIGZAG, SINE }

@export var pattern: Pattern = Pattern.STRAIGHT
@export var speed: float = 150.0
@export var amplitude: float = 100.0
@export var frequency: float = 2.0
@export var explosion_scene: PackedScene
@export var power_up_scene: PackedScene
@export var drop_chance: float = 0.2

var _time: float = 0.0
var _start_x: float = 0.0
var _is_dead: bool = false

func _ready() -> void:
	_start_x = position.x

func _physics_process(delta: float) -> void:
	_time += delta
	position.y += speed * delta
	match pattern:
		Pattern.ZIGZAG:
			position.x = _start_x + sin(_time * frequency) * amplitude
		Pattern.SINE:
			position.x = _start_x + sin(_time * frequency) * amplitude * 0.5

func hit() -> void:
	if _is_dead:
		return
	_is_dead = true
	_explode()
	GameState.add_score(100)
	_maybe_drop_power_up()
	queue_free()

func _explode() -> void:
	if explosion_scene:
		var explosion := explosion_scene.instantiate()
		explosion.global_position = global_position
		get_tree().current_scene.add_child(explosion)

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	if position.y > 0:
		queue_free()

func _maybe_drop_power_up() -> void:
	if randf() < drop_chance and power_up_scene:
		var power_up := power_up_scene.instantiate()
		power_up.global_position = global_position
		power_up.type = [power_up.Type.SHIELD, power_up.Type.DOUBLE_LASER, power_up.Type.EXTRA_LIFE].pick_random()
		get_tree().current_scene.add_child(power_up)
