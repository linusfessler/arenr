extends Area2D


export var angular_velocity_in_degrees = 360
export var lifetime_in_seconds = 15

var velocity = Vector2.ZERO
var _angular_velocity = deg2rad(angular_velocity_in_degrees)


func _ready():
	# TODO: detect collision only on server
	connect("body_entered", self, "_on_body_entered")
	yield(get_tree().create_timer(lifetime_in_seconds), "timeout")
	call_deferred("queue_free")


func _physics_process(delta):
	velocity.y += Gravity.VALUE
	rotation = velocity.angle()
#	rotation = lerp_angle(rotation, velocity.angle(), _angular_velocity * delta)
	position += velocity * delta


func _on_body_entered(body):
	call_deferred("_stop", body)


func _stop(body):
	set_physics_process(false)
	$Collider.disabled = true

	var temp = global_position
	get_parent().remove_child(self)
	body.add_child(self)
	global_position = temp
#	$AnimationPlayer.play("explode")
#	yield($AnimationPlayer, "animation_finished")
