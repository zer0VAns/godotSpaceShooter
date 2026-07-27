extends Area2D

enum Type { SHIELD, DOUBLE_LASER, EXTRA_LIFE }

@export var type: Type = Type.SHIELD
@export var fall_speed: float = 100.0

const TEXTURES := {
	Type.SHIELD: "res://assets/PNG/Power-ups/powerupBlue_shield.png",
	Type.DOUBLE_LASER: "res://assets/PNG/Power-ups/powerupYellow_bolt.png",
	Type.EXTRA_LIFE: "res://assets/PNG/Power-ups/powerupRed_star.png",
}

func _ready() -> void:
	$Sprite2D.texture = load(TEXTURES[type])

func _physics_process(delta: float) -> void:
	position.y += fall_speed * delta

func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("player_hitbox"):
		_apply_effect()
		queue_free()

func _apply_effect() -> void:
	match type:
		Type.SHIELD:
			Events.shield_collected.emit()
		Type.DOUBLE_LASER:
			Events.weapon_upgrade_collected.emit()
		Type.EXTRA_LIFE:
			GameState.lives += 1
			GameState.lives_changed.emit(GameState.lives)

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()
