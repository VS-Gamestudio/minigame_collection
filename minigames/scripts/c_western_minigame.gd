extends Node2D

@onready var chooseTimer: Timer = $ChooseTimer
@onready var actionTimer: Timer = $ActionTimer
@onready var stateLabel: Label = $UI/StateLabel
@onready var resultLabel: Label = $UI/ResultLabel
@onready var enemySprite: Sprite2D = $TestAnim/EnemySprite
@onready var animPlayer: AnimationPlayer = $TestAnim/AnimationPlayer

var rng = RandomNumberGenerator.new()

enum state {
	SHOOT,
	RELOAD,
	DODGE,
	MOCK
}

var chooseTime: float = 5.0
var actionTime: float = 4.0
var playerState: state = state.DODGE
var playerBullets: int = 2
var enemyBullets: int = 2

func _ready() -> void:
	chooseTimer.wait_time = chooseTime
	actionTimer.wait_time = actionTime
	enemySprite.frame = 0
	
	chooseTimer.start()
	setStateLabelColor(false)

func _process(delta: float) -> void:
	stateLabel.text = "Your state: "+str(state.find_key(playerState))
	if !chooseTimer.is_stopped():
		$UI/TimerLabel.text = str(int(chooseTimer.time_left))
	$UI/Label2.text = "\nPlayer Bullets: "+str(playerBullets) + "\nEnemy Bullets: "+str(enemyBullets)

func generateEnemyState() -> state:
	var enemyState: state
	var foundOne: bool = false
	while !foundOne:
		rng.randomize()
		enemyState = rng.randi_range(0, state.size()-1) as state
		if (enemyState == state.SHOOT and enemyBullets < 1) or (enemyState == state.RELOAD and enemyBullets >= 3):
			foundOne = false
		else:
			foundOne = true
	return enemyState

func setResult(won: bool):
	if won:
		resultLabel.text = "YOU WON!"
		resultLabel.label_settings.font_color = Color(0x9efa7eFF)
		enemySprite.frame = 4
	else:
		resultLabel.text = "YOU DIED"
		resultLabel.label_settings.font_color = Color(0xba2f49FF)
		enemySprite.frame = 3

func setStateLabelColor(locked: bool):
	if !locked:
		stateLabel.label_settings.font_color = Color(0x9efa7eFF)
	else:
		stateLabel.label_settings.font_color = Color(0xba2f49FF)

func setEnemyAnim(currentState: state):
	$UI/Label.text = "Enemy state: "+state.find_key(currentState)
	match currentState:
		state.SHOOT:
			enemySprite.frame = 0
			animPlayer.play("shoot_anim")
		state.RELOAD:
			enemySprite.frame = 1
		state.DODGE:
			enemySprite.frame = 2
			animPlayer.play("dodge_anim")
		state.MOCK:
			enemySprite.frame = 3

func _on_choose_timer_timeout() -> void:
	setStateLabelColor(true)
	
	var enemyState: state = generateEnemyState()
	setEnemyAnim(enemyState)
	await get_tree().create_timer(1.0).timeout
	match playerState:
		state.SHOOT:
			playerBullets -= 1
			match enemyState:
				state.SHOOT:
					enemyBullets -= 1
					actionTimer.start()
				state.RELOAD:
					enemyBullets += 1
					setResult(true)
				state.DODGE:
					actionTimer.start()
				state.MOCK:
					setResult(true)
		state.RELOAD:
			playerBullets += 1
			match enemyState:
				state.SHOOT:
					enemyBullets -= 1
					setResult(false)
				state.RELOAD:
					enemyBullets += 1
					actionTimer.start()
				state.DODGE:
					actionTimer.start()
				state.MOCK:
					actionTimer.start()
		state.DODGE:
			match enemyState:
				state.SHOOT:
					enemyBullets -= 1
					actionTimer.start()
				state.RELOAD:
					enemyBullets += 1
					actionTimer.start()
				state.DODGE:
					actionTimer.start()
				state.MOCK:
					setResult(false)
		state.MOCK:
			match enemyState:
				state.SHOOT:
					enemyBullets -= 1
					setResult(false)
				state.RELOAD:
					enemyBullets += 1
					actionTimer.start()
				state.DODGE:
					setResult(true)
				state.MOCK:
					actionTimer.start()

func _on_action_timer_timeout() -> void:
	chooseTimer.start()
	setStateLabelColor(false)
	enemySprite.frame = 0
	playerState = state.DODGE

func _on_shoot_button_pressed() -> void:
	if !chooseTimer.is_stopped() and playerBullets >= 1:
		playerState = state.SHOOT
func _on_reload_button_pressed() -> void:
	if !chooseTimer.is_stopped() and playerBullets < 3:
		playerState = state.RELOAD
func _on_dodge_button_pressed() -> void:
	if !chooseTimer.is_stopped():
		playerState = state.DODGE
func _on_mock_button_pressed() -> void:
	if !chooseTimer.is_stopped():
		playerState = state.MOCK
