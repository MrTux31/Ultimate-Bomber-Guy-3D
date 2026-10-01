extends Node


const RESPAWN_TIMER : int = 1
const PLAYER_SCENE : PackedScene = preload("res://src/entities/player/player.tscn")
const PLAYER_1_COLOR : Color = Color.BLUE
const PLAYER_2_COLOR : Color = Color.DEEP_PINK

@onready var player_1_spawn : Marker3D = $"../Players/spawns/spawn1"
@onready var player_2_spawn : Marker3D = $"../Players/spawns/spawn2"
@onready var hud_player_1 = $"../Hud/Player1Hud"
@onready var hud_player_2 = $"../Hud/Player2Hud"
@onready var camera = $"../Camera3D"
@onready var players_container = $"../Players"
@onready var bomb_manager = $BombManager
@onready var enemy_manager = $EnemyManager
@onready var hud_manager = $"HudManager"


#Dictionnary storing spawn positions and facing directions for players spawns
var players_spawn_data : Dictionary[Player, Dictionary] = {}

func _ready() -> void:
	call_deferred("_initialize_game")
	
func _initialize_game() -> void:
	#Setting up player one
	var player_1 : Player = create_player(player_1_spawn.position, 1, Vector2.RIGHT, PLAYER_1_COLOR)
	bomb_manager.setup(player_1)
	hud_manager.setup(player_1, hud_player_1)
	camera.add_node_to_follow(player_1)
	enemy_manager.all_enemy_dead.connect(_on_all_enemies_dead)
	
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("player_2_join"):
		add_player_2()

func create_player(position : Vector3, id : int, direction: Vector2, color : Color) -> Player:
	var player : Player = PLAYER_SCENE.instantiate()
	player.player_id = id
	player.player_color = color
	players_container.add_child(player)
	#Connecting signals
	player.lost_hp.connect(_on_player_lost_hp)
	player.dead.connect(_on_player_dead)
	#Saving spawn data
	players_spawn_data[player] = {"spawn_position" : position, "facing_direction": direction}
	player.spawn(position, direction)
	return player

### Add a second player to the game if they haven't already joined.
func add_player_2() -> void:
	var player_2_joined : bool = players_spawn_data.size() == 2
	if player_2_joined: 
		return
	var player_2 : Player = create_player(player_2_spawn.position, 2, Vector2.LEFT, PLAYER_2_COLOR)
	bomb_manager.setup(player_2)
	hud_manager.setup(player_2, hud_player_2)
	camera.add_node_to_follow(player_2)
	hud_manager.show_hud(player_2)	


func _on_player_lost_hp(player : Player) -> void :
	if player.is_alive():
		#Waiting to respawn
		await get_tree().create_timer(RESPAWN_TIMER).timeout
		player.respawn(players_spawn_data[player]["spawn_position"],players_spawn_data[player]["facing_direction"])
		
func _on_player_dead(_player : Player) -> void:
	_game_over()
	
func _on_all_enemies_dead() -> void:
	_victory()
	
func _game_over() -> void:
	get_tree().call_deferred("change_scene_to_file","res://src/ui/screens/game_over.tscn")

func _victory() -> void:
	get_tree().call_deferred("change_scene_to_file","res://src/ui/screens/victory.tscn")
