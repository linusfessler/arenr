extends Node


signal back
signal connected

onready var lobbyIdInput = $LobbyIdInput
onready var createLobby = $CreateLobby
onready var getLobby = $GetLobby


func _ready():
	get_tree().connect("connected_to_server", self, "_on_connected_to_server")
	get_tree().connect("connection_failed", self, "_on_connection_failed")
	
	var lobby_id = JavaScript.eval("""
		var urlString = window.location.href;
		var url = new URL(urlString);
		var lobbyId = url.searchParams.get("lobbyId");
		return lobbyId;
	""")
	
	if lobby_id:
		lobbyIdInput.text = lobby_id


func _on_HostButton_pressed():
	createLobby.request("%s/%s" % [Backend.URL, Backend.LOBBY_ENDPOINT], [], true, HTTPClient.METHOD_POST)


func _on_JoinButton_pressed():
	var lobby_id = lobbyIdInput.text
	getLobby.request("%s/%s/%s" % [Backend.URL, Backend.LOBBY_ENDPOINT, lobby_id], [], true, HTTPClient.METHOD_GET)


func _on_CreateLobby_request_completed(result, response_code, headers, body):
	if response_code == 200:
		Game.lobby = JSON.parse(body.get_string_from_utf8()).result
		
#		var upnp = UPNP.new()
#		upnp.discover()
#		upnp.add_port_mapping(Game.PORT)
		
		var peer = NetworkedMultiplayerENet.new()
		peer.create_server(Game.PORT, Game.MAX_PLAYERS)
		get_tree().network_peer = peer
		
		emit_signal("connected")
	else:
		print("Couldn't create lobby")


func _on_GetLobby_request_completed(result, response_code, headers, body):
	if response_code == 200:
		Game.lobby = JSON.parse(body.get_string_from_utf8()).result
		print("Joining lobby: %s" % Game.lobby)
		
		var peer = NetworkedMultiplayerENet.new()
		peer.create_client(Game.lobby.address, Game.PORT)
		get_tree().network_peer = peer
	else:
		print("Couldn't connect to lobby")


# Called on clients
func _on_connected_to_server():
	emit_signal("connected")


# Called on clients
func _on_connection_failed():
	print("Couldn't connect to server")
