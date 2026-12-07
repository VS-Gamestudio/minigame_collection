extends Node2D

@onready var ball: Area2D = $PongBall
@onready var player: Area2D = $Player
@onready var enemy: Area2D = $Enemy
@onready var playerLength: int = $Player/CollisionShape2D.shape.size.y
@onready var surviveTimer: Timer = $SurviveTimer
@onready var speedUpTimer: Timer = $SpeedUpTimer
@onready var timerLabel: Label = $UI/TimerLabel
@onready var statusLabel: Label = $UI/StatusLabel
@onready var ballHitSound: AudioStreamPlayer = $BallHitSound
@onready var winSound: AudioStreamPlayer = $WinSound
@onready var lostSound: AudioStreamPlayer = $LostSound

var rng = RandomNumberGenerator.new()

const MOUSE_WHEEL_SENSITIVITY: int = 2500
const SURVIVE_TIME: float = 90.0
const SPEED_UP_TIME: float = 6.0
const BALL_START_SPEED_X: float = 300.0
const BALL_START_SPEED_Y: float = 400.0

var enemySpeed: float = 400.0
var gameIsWon: bool = false
var gameIsLost: bool = false

func _ready() -> void:
	statusLabel.text = ""
	
	surviveTimer.wait_time = SURVIVE_TIME
	surviveTimer.start()
	
	speedUpTimer.wait_time = SPEED_UP_TIME
	speedUpTimer.start()
	
	setBall()

func _process(delta: float) -> void:
	timerLabel.text = str(int(round(surviveTimer.time_left)))
	
	checkBallPos()

func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("up") and (player.position.y - playerLength/2) > 0:
		player.position.y -= MOUSE_WHEEL_SENSITIVITY * delta
	if Input.is_action_just_pressed("down") and (player.position.y + playerLength/2) < 1080:
		player.position.y += MOUSE_WHEEL_SENSITIVITY * delta
	
	# check if ball hits wall at top or bottom
	if ball.position.y < 0 or ball.position.y > 1080:
		ball.velocity.y *= -1
		
		ballHitSound.play()
	
	# update ball position
	ball.position += ball.velocity * delta
	
	# update enemy position
	if enemy.position.y != ball.position.y:
		if (ball.position.y - enemy.position.y) > 0:
			enemy.position.y += enemySpeed * delta
		else:
			enemy.position.y -= enemySpeed * delta

func setBall():
	ball.hitSound = ballHitSound
	
	rng.randomize()
	var dirNum = rng.randi_range(0, 1)
	if dirNum == 0:
		ball.velocity.x = BALL_START_SPEED_X
	else:
		ball.velocity.x = -BALL_START_SPEED_X
	
	ball.velocity.y = BALL_START_SPEED_Y

func checkBallPos():
	if ball.position.x > 1920 and !gameIsLost:
		gameIsLost = true
		statusLabel.text = "You lost :("
		lostSound.play()

func _on_survive_timer_timeout() -> void:
	if !gameIsLost:
		gameIsWon = true
		statusLabel.text = "You won!"
		winSound.play()

func _on_speed_up_timer_timeout() -> void:
	ball.velocity *= 1.1
	enemySpeed *= 1.1
	
	speedUpTimer.start()
