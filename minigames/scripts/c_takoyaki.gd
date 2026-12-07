extends Control

const PHASE_TIME_MAX: float = 7.0
const PHASE_TIME_MIN: float = 3.0

var takoyakiState: Dictionary = {
	0: "RAW",
	1: "HALF_COOKED",
	2: "COOKED",
	3: "BURNED"
}

var rng = RandomNumberGenerator.new()

var side1State: int = 0
var side2State: int = 0
var currentSide: int = 1
var active: bool = true

signal scored(points: int)

func _ready() -> void:
	reset()

func setSprite(state: int, side: int):
	match takoyakiState[state]:
		"RAW":
			$Sprite2D.frame = 0
		"HALF_COOKED":
			$Sprite2D.frame = 1
		"COOKED":
			$Sprite2D.frame = 2
		"BURNED":
			$Sprite2D.frame = 3
	
	if side == 1:
		$Sprite2D.rotation_degrees = 0
	else:
		$Sprite2D.rotation_degrees = -90

func generatePhaseTime() -> float:
	rng.randomize()
	var time: float = randf_range(PHASE_TIME_MIN, PHASE_TIME_MAX)
	return time

func reset():
	side1State = 0
	side2State = 0
	currentSide = 1
	setSprite(side1State, currentSide)
	
	$Side1Timer.wait_time = generatePhaseTime()
	$Side2Timer.wait_time = generatePhaseTime()
	
	$Side1Timer.start()
	$Side2Timer.start()
	$Side1Timer.paused = true
	
	$SteamParticles.emitting = false

func stopEverything():
	$Side1Timer.stop()
	$Side2Timer.stop()
	active = false

func _on_click_button_pressed() -> void:
	if active:
		if currentSide == 1:
			currentSide = 2
			$Side2Timer.paused = true
			$Side1Timer.paused = false
			setSprite(side2State, currentSide)
			if takoyakiState[side1State] == "COOKED":
				$SteamParticles.emitting = true
			else:
				$SteamParticles.emitting = false
		else:
			currentSide = 1
			$Side1Timer.paused = true
			$Side2Timer.paused = false
			setSprite(side1State, currentSide)
			if takoyakiState[side2State] == "COOKED":
				$SteamParticles.emitting = true
			else:
				$SteamParticles.emitting = false

func _on_side_1_timer_timeout() -> void:
	side1State = side1State + 1
	if takoyakiState[side1State] == "COOKED":
		$SteamParticles.emitting = true
	if takoyakiState[side1State] != "BURNED":
		$Side1Timer.start()

func _on_side_2_timer_timeout() -> void:
	side2State = side2State + 1
	if takoyakiState[side2State] == "COOKED":
		$SteamParticles.emitting = true
	if takoyakiState[side2State] != "BURNED":
		$Side2Timer.start()

func _on_finish_button_pressed() -> void:
	if active:
		$Sprite2D.hide()
		$FinishButton.visible = false
		$SteamParticles.emitting = false
		$PointsLabel.visible = true
		
		if takoyakiState[side1State] == "COOKED" and takoyakiState[side2State] == "COOKED":
			$PointsLabel.text = "+100 points"
			emit_signal("scored", 100)
		elif takoyakiState[side1State] == "BURNED" or takoyakiState[side2State] == "BURNED":
			$PointsLabel.text = "0 points"
		else:
			$PointsLabel.text = "+10 points"
			emit_signal("scored", 10)
		
		await get_tree().create_timer(2.0).timeout
		reset()
		$PointsLabel.visible = false
		$Sprite2D.show()
		$FinishButton.visible = true
