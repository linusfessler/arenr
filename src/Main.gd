extends Node2D


var Game = preload("res://src/Game/Game.tscn")


func _load_game():
	get_tree().remove_child($Lobby)
	get_tree().add_child(Game.instance())
