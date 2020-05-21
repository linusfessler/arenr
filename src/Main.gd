extends Node2D


const GAME = preload("res://src/Game/Game.tscn")
const PLAYER = preload("res://src/Player/Player.tscn")


func _on_Lobby_start_clicked():
	rpc("load_game")


remotesync func load_game():
	$Lobby.queue_free()
	var game = GAME.instance()
	add_child(game)
	
	for peer_id in Game.players.keys():
		var player = PLAYER.instance()
		player.set_name(Game.players[peer_id].name)
		player.set_network_master(peer_id)
		game.get_node("Players").add_child(player)
