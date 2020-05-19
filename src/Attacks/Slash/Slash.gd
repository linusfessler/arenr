extends Node2D


onready var animatedSprite = $AnimatedSprite
onready var slash_sound = $SlashSound


func _ready():
	animatedSprite.connect("animation_finished", self, "_on_animation_finished")
	_reset_attack()


func _input(event):
	if event.is_action_pressed("attack"):
		if _can_attack():
			_attack()


func _on_animation_finished():
	_reset_attack()


func _can_attack():
	return !animatedSprite.is_playing()


func _attack():
	look_at(get_global_mouse_position())
	
	animatedSprite.show()
	animatedSprite.play()
	slash_sound.play()


func _reset_attack():
	animatedSprite.hide()
	animatedSprite.stop()
	animatedSprite.frame = 0
