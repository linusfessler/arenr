extends Node


signal back
signal started

const LOBBY_PLAYER = preload("res://src/LobbyPlayer.tscn")

onready var lobby_id = $LobbyId
onready var player_list = $PlayerList
onready var start_button = $StartButton
onready var delete_lobby = $DeleteLobby

var upnp = UPNP.new()
var discover_router_thread = Thread.new()


func _ready():
	get_tree().connect("network_peer_connected", self, "_on_network_peer_connected")
	get_tree().connect("network_peer_disconnected", self, "_on_network_peer_disconnected")
	get_tree().connect("server_disconnected", self, "_on_server_disconnected")
	
	# Discover router in background
	discover_router_thread.start(self, "_discover_router")


func _exit_tree():
	discover_router_thread.wait_to_finish()
	_exit_lobby()


# Threads can only run functions with an argument
func _discover_router(_unused):
	upnp.discover()


func enter_lobby():
	start_button.visible = get_tree().is_network_server()
	lobby_id.text = Game.lobby.id
	
	if get_tree().is_network_server():
		# Create player for host
		var peer_id = get_tree().get_network_peer().get_unique_id()
		_create_player(peer_id)
		
		# Add port mapping
#		discover_router_thread.wait_to_finish()
		upnp.add_port_mapping(Game.PORT)

func _exit_lobby():
	# Delete lobby
	delete_lobby.request("%s/%s/%s" % [Backend.URL, Backend.LOBBY_ENDPOINT, lobby_id], [], true, HTTPClient.METHOD_DELETE)
	
	# Delete port mapping
	discover_router_thread.wait_to_finish()
	upnp.delete_port_mapping(Game.PORT)
	
	emit_signal("back")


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
func _on_server_disconnected():
	print("Kicked from server")
	_exit_lobby()


func _on_PlayerNameInput_text_changed(player_name):
	var peer_id = get_tree().get_network_peer().get_unique_id()
	var player = Game.players[peer_id];
	player.name = player_name
	rpc("_update_player", player)


func _on_StartButton_pressed():
	emit_signal("started")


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
