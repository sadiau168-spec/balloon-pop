extends Area2D

var speed = 150.0
var is_bomb = false

signal popped(points)
signal escaped

func setup(new_speed, make_bomb, bomb_texture):
	speed = new_speed
	is_bomb = make_bomb
	if is_bomb:
		$Sprite2D.texture = bomb_texture
		$Sprite2D.modulate = Color.WHITE # Keeps the bomb its normal color
	else:
		# Picks a random bright color!
		var colors = [Color.RED, Color.YELLOW, Color.GREEN, Color.DEEP_PINK, Color.ORANGE, Color.CYAN]
		$Sprite2D.modulate = colors.pick_random()

func _process(delta):
	# Move upward
	position.y -= speed * delta
	
	# Check if it floated off the top of the screen
	if position.y < -100:
		if not is_bomb:
			escaped.emit() # Triggers the "Boo!" sound
		queue_free()

func _input_event(viewport, event, shape_idx):
	# Check if the player clicked on it
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if is_bomb:
			popped.emit(-5) # Lose 5 points for clicking a bomb!
		else:
			popped.emit(1)  # Gain 1 point for popping a balloon!
		queue_free()
