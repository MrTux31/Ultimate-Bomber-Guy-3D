extends Node

@onready var camera = $"../Camera3D"
@onready var players_container = $"../Players"
@onready var player1_respawn_timer = $Player1RespawnTimer

const PLAYER_SCENE : PackedScene = preload("res://src/entities/player/player.tscn")
@onready var spawns = [$"../Players/spawns/spawn1", $"../Players/spawns/spawn2"]

var player_1 : Player
var respawn_timers : Dictionary[Player, Timer]

const SPAWN_INDEX = 0

func _ready() -> void:
	create_player(SPAWN_INDEX)
	
func create_player(spawn : int) -> void:
	#Adding player to the container
	player_1 = PLAYER_SCENE.instantiate()
	players_container.add_child(player_1)
	#Getting a spawn marker
	var spawn_marker : Marker3D = spawns[spawn]
	#Place the player
	player_1.spawn(spawn_marker.position, Vector2.RIGHT)
	#Connecting signals
	player_1.bomb_requested.connect($BombManager._on_player_bomb_requested)
	player_1.lost_hp.connect(_on_player_lost_hp)
	player_1.dead.connect(_on_player_dead)
	#Setup the camera to follow the player
	camera.setup(player_1)
	
	#Adding the timer
	respawn_timers[player_1] = player1_respawn_timer
	print(player_1.global_position)
	
func _on_player_lost_hp(player : Player) -> void :
	#Start timer for the respawn of the player
	respawn_timers[player].start()

func _on_player_1_respawn_timer_timeout() -> void:
	player_1.spawn(spawns[SPAWN_INDEX].position, Vector2.RIGHT)
 

func _on_player_dead(_player : Player) -> void:
	print("Joueur mort")
