extends Node


const MAIN_MENU = preload("res://src/MainMenu.tscn")
const GAME = preload("res://src/Game.tscn")
const PLAYER = preload("res://src/Player/Player.tscn")


func _ready():
	_load_main_menu()


func _remove_children():
	for scene in get_children():
		scene.queue_free()

func _load_main_menu():
	_remove_children()
	
	var main_menu = MAIN_MENU.instance()
	main_menu.connect("started", self, "_started")
	add_child(main_menu)

func _started():
	rpc("load_game")

remotesync func load_game():
	_remove_children()
	
	var game = GAME.instance()
#	main_menu.connect("ended", self, "_ended")
	
	# TODO: Should be the game's responsibility
	for peer_id in Game.players.keys():
		var player = PLAYER.instance()
		player.set_name(Game.players[peer_id].name)
		player.set_network_master(peer_id)
		game.get_node("Players").add_child(player)
	
	add_child(game)
