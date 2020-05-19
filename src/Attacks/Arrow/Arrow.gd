extends KinematicBody2D


export var angular_velocity_in_degrees = 360
export var lifetime_in_seconds = 15

var velocity = Vector2.ZERO
var _angular_velocity = deg2rad(angular_velocity_in_degrees)

func _ready():
	yield(get_tree().create_timer(lifetime_in_seconds), "timeout")
	queue_free()

#func _physics_process(delta):
#	rotation = linear_velocity.angle()
#	pass
#func _process(delta):
	#rotation = lerp_angle(rotation, linear_velocity.angle(), rotation_speed)

#func _integrate_forces(state):
	#print(state.transform.x.angle())
#	rotation = linear_velocity.angle()
#	rotation = lerp_angle(rotation, linear_velocity.angle(), rotation_speed)
#	print(linear_velocity.angle())
#	rotation = lerp_angle(state.transform.x.angle(), linear_velocity.normalized().angle(), rotation_speed)
	#print(target_angle)
	#state.set("rotation", lerp_angle(state.transform, linear_velocity.angle(), rotation_speed))
	#state.transform = Transform2D(i, state.transform.get_origin())
	
	#state.set("rotation", lerp_angle(state.transform, linear_velocity.angle(), rotation_speed))
#	pass
	#rotation = lerp_angle(rotation, linear_velocity.angle(), rotation_speed)


#func _body_entered(body):
#	print(body)
#	disconnect("body_entered", self, "_body_entered")
#	mode = MODE_KINEMATIC
#
#	var pos = global_position
#	get_parent().remove_child(self)
#	body.add_child(self)
#	global_position = pos


func _physics_process(delta):
	velocity.y += Gravity.VALUE

	rotation = lerp_angle(rotation, velocity.angle(), _angular_velocity * delta)

	var collision = move_and_collide(velocity * delta)
	if collision:
		set_physics_process(false)
		$Collider.disabled = true
		
		var temp = global_position
		get_parent().remove_child(self)
		collision.collider.add_child(self)
		global_position = temp
