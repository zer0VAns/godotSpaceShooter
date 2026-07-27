extends CharacterBody2D

@export var speed: float = 400.0
@export var laser_scene: PackedScene
@export var fire_cooldown: float = 0.25

var _has_shield: bool = false
var _double_laser: bool = false


func _physics_process(delta: float) -> void:
	var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = input_dir * speed
	move_and_slide()
	_clamp_to_screen()

func _clamp_to_screen() -> void:
	var screen_size := get_viewport_rect().size
	position.x = clamp(position.x, 16, screen_size.x - 16)
	position.y = clamp(position.y, 16, screen_size.y - 16)

var _can_fire := true

func _process(_delta: float) -> void:
	if Input.is_action_pressed("shoot") and _can_fire:
		_fire()


func _fire() -> void:
	_can_fire = false
	if _double_laser:
		_spawn_laser($Muzzle.global_position + Vector2(-10, 0))
		_spawn_laser($Muzzle.global_position + Vector2(10, 0))
	else:
		_spawn_laser($Muzzle.global_position)
	$AudioStreamPlayer2D.play()
	await get_tree().create_timer(fire_cooldown).timeout
	_can_fire = true
	
func _ready() -> void:
	$HitboxArea.area_entered.connect(_on_hitbox_area_entered)
	Events.shield_collected.connect(_activate_shield)
	Events.weapon_upgrade_collected.connect(_activate_double_laser)


func _on_hitbox_area_entered(area: Area2D) -> void:
	print("Player detectó: ", area.name, " | grupos: ", area.get_groups())
	if area.is_in_group("enemies"):
		if _has_shield:
			area.hit()
		else:
			area.hit()
			_take_damage()
	elif area.is_in_group("enemy_lasers"):
		if not _has_shield:
			_take_damage()
		area.queue_free()

func _take_damage() -> void:
	GameState.lose_life()

func _activate_shield() -> void:
	_has_shield = true
	$ShieldSprite.visible = true  # agregar un Sprite2D hijo con shield3.png
	await get_tree().create_timer(5.0).timeout
	_has_shield = false
	$ShieldSprite.visible = false

func _activate_double_laser() -> void:
	_double_laser = true
	await get_tree().create_timer(8.0).timeout
	_double_laser = false

func _spawn_laser(pos: Vector2) -> void:
	var laser := laser_scene.instantiate()
	laser.global_position = pos
	get_tree().current_scene.add_child(laser)
