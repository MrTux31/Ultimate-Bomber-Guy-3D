extends Node

@onready var camera = $"../Camera3D"
@onready var players_container = $"../Players"
@onready var player1_respawn_timer = $Player1RespawnTimer
@onready var enemy_manager = $EnemyManager
@onready var hud_manager = $"HudManager"
@onready var hud_player_1 = $"../Hud/Player1Hud"
const RESPAWN_TIMER : int = 1

const PLAYER_SCENE : PackedScene = preload("res://src/entities/player/player.tscn")
@onready var spawns = [$"../Players/spawns/spawn1", $"../Players/spawns/spawn2"]

var player_1 : Player
var respawn_timers : Dictionary[Player, Timer]
#await get_tree().create_timer(1).timeout
const SPAWN_INDEX = 0

func _ready() -> void:
	call_deferred("_initialize_game")
	
func _initialize_game() -> void:
	create_player(SPAWN_INDEX)
	enemy_manager.all_enemy_dead.connect(_on_all_enemies_dead)
	hud_manager.setup(player_1, hud_player_1)
	
func create_player(spawn : int) -> void:
	player_1 = PLAYER_SCENE.instantiate()
	players_container.add_child(player_1)
	var spawn_marker : Marker3D = spawns[spawn]
	#Connecting signals
	player_1.bomb_requested.connect($BombManager._on_player_bomb_requested)
	player_1.lost_hp.connect(_on_player_lost_hp)
	player_1.dead.connect(_on_player_dead)
	camera.setup(player_1)
	player_1.spawn(spawn_marker.position, Vector2.RIGHT)
	respawn_timers[player_1] = player1_respawn_timer
	
	
func _on_player_lost_hp(player : Player) -> void :
	if player.is_alive():
		#Start timer for the respawn of the player
		respawn_timers[player].start()
		
func _on_player_1_respawn_timer_timeout() -> void:
	player_1.respawn(spawns[SPAWN_INDEX].position, Vector2.RIGHT)
 
func _on_player_dead(_player : Player) -> void:
	_game_over()
	
func _on_all_enemies_dead() -> void:
	_victory()
	
func _game_over() -> void:
	get_tree().call_deferred("change_scene_to_file","res://src/ui/screens/game_over.tscn")

func _victory() -> void:
	get_tree().call_deferred("change_scene_to_file","res://src/ui/screens/victory.tscn")
