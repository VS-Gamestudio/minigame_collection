extends Control

func _on_pong_button_pressed() -> void:
	get_tree().call_deferred("change_scene_to_file", "res://scenes/sc_pong_minigame.tscn")

func _on_western_button_pressed() -> void:
	get_tree().call_deferred("change_scene_to_file", "res://scenes/sc_western_minigame.tscn")

func _on_takoyaki_button_pressed() -> void:
	get_tree().call_deferred("change_scene_to_file", "res://scenes/sc_takoyaki_minigame.tscn")
