extends KinematicBody2D


export var action_left = "left"
export var action_right = "right"
export var action_jump = "jump"

export var movement_speed = 100
export var jump_speed = -300

onready var animatedSprite = $AnimatedSprite

var velocity = Vector2.ZERO
#var jumping = false


func _process(delta):
	var look_direction = get_global_mouse_position() - global_position
	_update_animation_direction(look_direction)
	
	_play_animation(velocity)


func _physics_process(delta):
	velocity.x = 0
	if Input.is_action_pressed(action_left):
		velocity.x = -movement_speed
	if Input.is_action_pressed(action_right):
		velocity.x = movement_speed
	
	velocity.y += Gravity.VALUE
	
#	if is_on_floor():
#		# Don't slide down on slopes
#		velocity.y = 0
#
#		if Input.is_action_pressed(action_jump):
#			velocity.y = jump_speed
	
	if Input.is_action_pressed(action_jump) and is_on_floor():
#		jumping = true
		velocity.y = jump_speed
	
#	var snap = 32 * Vector2.DOWN
#	if jumping:
#		snap = Vector2.ZERO
	
	#velocity = move_and_slide_with_snap(velocity, snap, Vector2.UP)
	velocity = move_and_slide(velocity, Vector2.UP)
	
#	if is_on_floor():
#		jumping = false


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
