extends Node


signal started

onready var connect_to_lobby = $ConnectToLobby
onready var lobby = $Lobby


func _on_ConnectToLobby_connected():
	connect_to_lobby.visible = false
	lobby.enter_lobby() # FIXME: dynamically add/remove scenes and move enter_lobby code() to _ready()
	lobby.visible = true


func _on_Lobby_started():
	emit_signal("started")
