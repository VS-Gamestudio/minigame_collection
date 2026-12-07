extends Node

func _input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("exit"):
		get_tree().call_deferred("change_scene_to_file", "res://scenes/sc_main_hub.tscn")
