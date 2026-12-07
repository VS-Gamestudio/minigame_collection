extends Control

@onready var rodSprite: Sprite2D = $RodSprite

var rodInWater: bool = false

func _process(delta: float) -> void:
	if rodInWater:
		var mousePos: Vector2 = get_viewport().get_mouse_position()

func _input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("mouse_left_click") and !rodInWater:
		var mousePos: Vector2 = get_viewport().get_mouse_position()
		$RodSplashesSprite.position = mousePos
		rodInWater = true

func _on_retrieve_button_pressed() -> void:
	$RodSplashesSprite.position = Vector2(-100, -100)
	rodInWater = false
