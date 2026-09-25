extends Node

@onready var camera = $"../Camera3D"
@onready var players_container = $"../Players"

const PLAYER_SCENE : PackedScene = preload("res://src/entities/player/player.tscn")
@onready var spawns = [$"../Players/spawns/spawn1", $"../Players/spawns/spawn2"]

func _ready() -> void:
	create_player(0)
	
func create_player(spawn : int) -> void:
	#Adding player to the container
	var current_player : Player = PLAYER_SCENE.instantiate()
	players_container.add_child(current_player)
	#Getting a spawn marker
	var spawn_marker : Marker3D = spawns[spawn]
	#Place the player
	current_player.spawn(spawn_marker.position, Vector2.RIGHT)
	#Connecting the bomb signal
	current_player.bomb_requested.connect($BombManager._on_player_bomb_requested)
	#Setup the camera to follow the player
	camera.setup(current_player)
