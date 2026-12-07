extends Control

const SURVIVE_TIME: float = 90.0

var score: int = 0

func _ready() -> void:
	for child in $Takoyakis.get_children():
		child.connect("scored", addPoints)
	$FinishedLabel.visible = false
	$SurviveTimer.wait_time = SURVIVE_TIME
	$SurviveTimer.start()

func addPoints(points: int):
	score += points
	$ScoreLabel.text = "Score: "+str(score)

func _process(delta: float) -> void:
	$TimerLabel.text = str(int(round($SurviveTimer.time_left)))

func _on_survive_timer_timeout() -> void:
	$FinishedLabel.visible = true
	for child in $Takoyakis.get_children():
		child.stopEverything()
