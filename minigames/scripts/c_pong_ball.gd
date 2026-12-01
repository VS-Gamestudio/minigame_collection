extends Area2D

var hitSound = null

var velocity: Vector2 = Vector2(0, 0)

func _on_area_entered(area: Area2D) -> void:
	velocity *= -1
	
	if hitSound != null:
		hitSound.play()
