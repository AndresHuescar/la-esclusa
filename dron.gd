extends CharacterBody2D

var direccion: float = 1.0

func _physics_process(_delta: float) -> void:
	if position.y >= 406.0:
		direccion = -1.0
	elif position.y <= 174.0:
		direccion = 1.0
	velocity = Vector2(0, direccion * 115.0)
	move_and_slide()
