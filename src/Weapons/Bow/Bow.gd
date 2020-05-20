extends Node2D


const Arrow = preload("res://src/Attacks/Arrow/Arrow.tscn")

export var arrow_speed = 250
#export var collision_exception_seconds = 0.1

onready var audio_stream_player = $AudioStreamPlayer
onready var animated_sprite = $AnimatedSprite


func _input(event):
	if event.is_action_pressed("attack"):
		audio_stream_player.play()
		
		var arrow = Arrow.instance()
		
		# Position
		arrow.global_position = animated_sprite.global_position
		
		# Direction and velocity
		var direction = (get_global_mouse_position() - arrow.global_position).normalized()
		arrow.rotation = direction.angle()
		arrow.velocity = arrow_speed * direction
		
		# Disable collision with player
#		arrow.add_collision_exception_with(get_parent())
		
		# Add arrow
		get_tree().get_root().add_child(arrow)
		
		# Wait
#		yield(get_tree().create_timer(collision_exception_seconds), "timeout")
		
		# If not despawned yet
#		if is_instance_valid(arrow):
			# Enable collision with player
#			arrow.remove_collision_exception_with(get_parent())


func _physics_process(delta):
	look_at(get_global_mouse_position())
