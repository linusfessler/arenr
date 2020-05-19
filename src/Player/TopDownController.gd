extends KinematicBody2D


export var action_up = "up"
export var action_left = "left"
export var action_down = "down"
export var action_right = "right"
export var movement_speed = 100

onready var animatedSprite = $AnimatedSprite


func _physics_process(delta):
	var direction = _get_direction()
	_update_animation_direction(direction)
	
	var movement = movement_speed * direction
	var movement_actual = move_and_slide(movement)
	_play_animation(movement_actual)


func _get_direction():
	var sum = Vector2.ZERO
	if Input.is_action_pressed(action_up):
		sum += Vector2.UP
	if Input.is_action_pressed(action_left):
		sum += Vector2.LEFT
	if Input.is_action_pressed(action_down):
		sum += Vector2.DOWN
	if Input.is_action_pressed(action_right):
		sum += Vector2.RIGHT
	return sum.normalized()


func _play_animation(movement_actual):
	if movement_actual == Vector2.ZERO:
		animatedSprite.play("idle")
	else:
		animatedSprite.play("running")


func _update_animation_direction(direction):
	var direction_h = direction.x
	
	if direction_h < 0:
		animatedSprite.flip_h = true
	elif direction_h > 0:
		animatedSprite.flip_h = false
