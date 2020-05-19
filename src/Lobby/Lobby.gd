extends Node2D


export var port = 4242
export var max_player = 8

#var player_infos = {}
#var player_info = { name = "Linus" }


func _ready():
	get_node("CenterContainer/VBoxContainer/HostButton").connect("pressed", self, "_on_HostButton_pressed")
	get_node("CenterContainer/VBoxContainer/JoinButton").connect("pressed", self, "_on_JoinButton_pressed")
	
	get_tree().connect("network_peer_connected", self, "_player_connected")
	get_tree().connect("network_peer_disconnected", self, "_player_disconnected")
	get_tree().connect("connected_to_server", self, "_connected_ok")
	get_tree().connect("connection_failed", self, "_connected_fail")
	get_tree().connect("server_disconnected", self, "_server_disconnected")


func _on_HostButton_pressed():
	print("Host")
	var peer = NetworkedMultiplayerENet.new()
	peer.create_server(port, max_player)
	get_tree().network_peer = peer


func _on_JoinButton_pressed():
	print("Join")
	var peer = NetworkedMultiplayerENet.new()
	peer.create_client("127.0.0.1", port)
	get_tree().network_peer = peer


func _player_connected(id):
	print("Player connected " + id)
	# Called on both clients and server when a peer connects. Send my info to it.
	#rpc_id(id, "register_player", my_info)


func _player_disconnected(id):
	print("Player disconnected " + id)
	#player_info.erase(id) # Erase player from info.


func _connected_ok():
	print("Connected to server")


func _server_disconnected():
	print("Kicked from server")


func _connected_fail():
	print("Couldn't connect to server")


remote func register_player(info):
	# Get the id of the RPC sender.
	var id = get_tree().get_rpc_sender_id()
	# Store the info
#	player_infos[id] = info

	# Call function to update lobby UI here
