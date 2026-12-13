extends Node2D

@export var balloon_scene: PackedScene
@export var bomb_texture: Texture2D

var score = 0
var best_score = 0
var time_left = 30
var current_speed = 150.0
var game_running = false
var shake_amount = 0.0

func _ready():
	load_best_score()

func _process(delta):
	# Handles the screen shake smoothly
	if shake_amount > 0:
		$Camera2D.offset = Vector2(randf_range(-shake_amount, shake_amount), randf_range(-shake_amount, shake_amount))
		shake_amount = lerp(shake_amount, 0.0, 10.0 * delta)
	else:
		$Camera2D.offset = Vector2.ZERO

func start_game():
	score = 0
	time_left = 30
	current_speed = 150.0
	game_running = true
	
	$CanvasLayer/ScoreLabel.text = "Score: 0"
	$CanvasLayer/TimeLabel.text = "Time: 30"
	$CanvasLayer/StartScreen.hide()
	$CanvasLayer/GameOverScreen.hide()
	
	$SpawnTimer.start()
	$GameTimer.start()

func _on_spawn_timer_timeout():
	if not game_running:
		return
		
	var b = balloon_scene.instantiate()
	var screen_width = get_viewport_rect().size.x
	b.position = Vector2(randf_range(60, screen_width - 60), get_viewport_rect().size.y + 50)
	
	var make_bomb = randf() < 0.2
	b.setup(current_speed, make_bomb, bomb_texture)
	
	# Pass the balloon itself so we know WHERE it exploded!
	b.popped.connect(_on_balloon_popped.bind(b))
	b.escaped.connect(_on_balloon_escaped)
	
	add_child(b)

func _on_balloon_popped(points, balloon_node):
	if not game_running:
		return
		
	score = max(0, score + points)
	$CanvasLayer/ScoreLabel.text = "Score: " + str(score)
	
	if points < 0:
		# BOMB HIT!
		$BoomPlayer.play()
		shake_amount = 18.0 # Shake screen!
		
		# Move particles to the bomb's spot and explode!
		$ExplosionParticles.position = balloon_node.position
		$ExplosionParticles.restart()
		
		# Flash screen orange briefly
		$FlashRect.color.a = 0.5
		var tween = create_tween()
		tween.tween_property($FlashRect, "color:a", 0.0, 0.25)
	else:
		# NORMAL BALLOON POPPED!
		$PopPlayer.play()

func _on_balloon_escaped():
	if game_running:
		$BooPlayer.play()

func _on_game_timer_timeout():
	time_left -= 1
	$CanvasLayer/TimeLabel.text = "Time: " + str(time_left)
	current_speed += 35.0
	
	if time_left <= 0:
		end_game()

func end_game():
	game_running = false
	$SpawnTimer.stop()
	$GameTimer.stop()
	
	if score > best_score:
		best_score = score
		save_best_score()
		
	$CanvasLayer/GameOverScreen/FinalScoreLabel.text = "Score: " + str(score)
	$CanvasLayer/GameOverScreen/BestScoreLabel.text = "Best Score: " + str(best_score)
	$CanvasLayer/GameOverScreen.show()

func _on_start_button_pressed():
	start_game()

func _on_restart_button_pressed():
	start_game()

func save_best_score():
	var file = FileAccess.open("user://savegame.save", FileAccess.WRITE)
	file.store_32(best_score)

func load_best_score():
	if FileAccess.file_exists("user://savegame.save"):
		var file = FileAccess.open("user://savegame.save", FileAccess.READ)
		best_score = file.get_32()
