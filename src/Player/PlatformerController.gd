extends KinematicBody2D


export var action_left = "left"
export var action_right = "right"
export var action_jump = "jump"

export var movement_speed = 100
export var jump_speed = -300

onready var animated_sprite = $AnimatedSprite

var velocity = Vector2.ZERO


func _process(delta):
	if not is_network_master():
		return
	
	var look_direction = get_global_mouse_position() - global_position
	var flip_h = look_direction.x < 0
	if animated_sprite.flip_h != flip_h:
		rpc("_set_sprite_direction", flip_h)


func _physics_process(delta):
	if not is_network_master():
		return
	
	var velocity_old = velocity
	
	# Horizontal input
	velocity.x = 0
	if Input.is_action_pressed(action_left):
		velocity.x = -movement_speed
	if Input.is_action_pressed(action_right):
		velocity.x = movement_speed
	
	# Jump input or gravity
	if Input.is_action_pressed(action_jump) and is_on_floor():
		velocity.y = jump_speed
	else:
		velocity.y += Gravity.VALUE
	
	# Actual movement
	velocity = move_and_slide(velocity, Vector2.UP)
	
	# Animation
	if velocity_old == Vector2.ZERO && velocity != Vector2.ZERO:
		rpc("_play_sprite_animation", "running")
	elif velocity_old != Vector2.ZERO && velocity == Vector2.ZERO:
		rpc("_play_sprite_animation", "idle")
	
	# Position
	rpc_unreliable("_sync_position", position)


remotesync func _play_sprite_animation(animation):
	animated_sprite.play(animation)


remotesync func _set_sprite_direction(flip_h):
	animated_sprite.flip_h = flip_h


puppet func _sync_position(new_position):
	position = new_position
