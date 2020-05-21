extends Node2D


const ARROW = preload("res://src/Attacks/Arrow/Arrow.tscn")

export var arrow_speed = 250
#export var collision_exception_seconds = 0.1

onready var audio_stream_player = $AudioStreamPlayer
onready var animated_sprite = $AnimatedSprite


func _input(event):
	if not is_network_master():
		return
	
	if event.is_action_pressed("attack"):
		audio_stream_player.play()
		
		var arrow_global_position = animated_sprite.global_position
		var arrow_direction = (get_global_mouse_position() - arrow_global_position).normalized()
		var arrow_rotation = arrow_direction.angle()
		var arrow_velocity = arrow_speed * arrow_direction
		rpc("_spawn_arrow", arrow_global_position, arrow_rotation, arrow_velocity)
		
		# Disable collision with player
#		arrow.add_collision_exception_with(get_parent())
		
		# Add arrow
#		get_tree().get_root().add_child(arrow)
		
		# Wait
#		yield(get_tree().create_timer(collision_exception_seconds), "timeout")
		
		# If not despawned yet
#		if is_instance_valid(arrow):
			# Enable collision with player
#			arrow.remove_collision_exception_with(get_parent())


func _process(delta):
	if is_network_master():
		look_at(get_global_mouse_position())
		rpc("_sync_rotation", rotation)


remotesync func _spawn_arrow(global_position, rotation, velocity):
	var arrow = ARROW.instance()
	
	arrow.global_position = global_position
	arrow.rotation = rotation
	arrow.velocity = velocity
	
	get_tree().get_root().add_child(arrow)


remote func _sync_rotation(new_rotation):
	rotation = new_rotation
	
