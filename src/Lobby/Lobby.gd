extends Node2D


signal start_clicked

const LOBBY_PLAYER = preload("res://src/Lobby/LobbyPlayer.tscn")

export var port = 4242
export var max_player = 8

onready var player_list = $CenterContainer/Lobby/PlayerList


func _ready():
	get_tree().connect("network_peer_connected", self, "_on_network_peer_connected")
	get_tree().connect("network_peer_disconnected", self, "_on_network_peer_disconnected")
	get_tree().connect("connected_to_server", self, "_on_connected_to_server")
	get_tree().connect("connection_failed", self, "_on_connection_failed")
	get_tree().connect("server_disconnected", self, "_on_server_disconnected")


func _enter_lobby():
	$CenterContainer/Entry.visible = false
	$CenterContainer/Lobby.visible = true
	$CenterContainer/Lobby/StartButton.visible = get_tree().is_network_server()


func _exit_lobby():
	$CenterContainer/Entry.visible = true
	$CenterContainer/Lobby.visible = false


func _on_HostButton_pressed():
	var peer = NetworkedMultiplayerENet.new()
	peer.create_server(port, max_player)
	get_tree().network_peer = peer
	
	_enter_lobby()
	_create_player(peer.get_unique_id())


func _on_JoinButton_pressed():
	var peer = NetworkedMultiplayerENet.new()
	peer.create_client("127.0.0.1", port)
	get_tree().network_peer = peer


func _on_PlayerNameInput_text_changed(player_name):
	var peer_id = get_tree().get_network_peer().get_unique_id()
	var player = Game.players[peer_id];
	player.name = player_name
	rpc("_update_player", player)


func _on_StartButton_pressed():
	emit_signal("start_clicked")


# Called on server for all clients, called on clients for server and self
func _on_network_peer_connected(peer_id):
	if get_tree().is_network_server():
		rpc_id(peer_id, "_init_players", Game.players)
		rpc("_create_player", peer_id)


# Called on clients and server
func _on_network_peer_disconnected(peer_id):
	Game.players.erase(peer_id)
	_render()


# Called on clients
func _on_connected_to_server():
	_enter_lobby()


# Called on clients
func _on_connection_failed():
	print("Couldn't connect to server")


# Called on clients
func _on_server_disconnected():
	_exit_lobby()


remote func _init_players(players):
	Game.players = players
	_render()


remotesync func _create_player(peer_id):
	Game.players[peer_id] = {
		name = str(peer_id)
	}
	_render()


remotesync func _update_player(player):
	var peer_id = get_tree().get_rpc_sender_id()
	Game.players[peer_id] = player
	_render()


func _render():
	# Remove current lobby players
	for lobby_player in player_list.get_children():
		lobby_player.queue_free()
	
	# Add new lobby players
	for peer_id in Game.players.keys():
		var player = Game.players[peer_id]
		var lobby_player = LOBBY_PLAYER.instance()
		lobby_player.text = player.name
		player_list.add_child(lobby_player)
