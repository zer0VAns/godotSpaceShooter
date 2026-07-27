extends Area2D

@export var speed: float = 500.0

func _physics_process(delta: float) -> void:
	position.y += speed * delta  # se mueve hacia ABAJO, al revés que el del jugador

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()

func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("player_hitbox"):
		queue_free()
