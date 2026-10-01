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
	_prepare_player_for_game(player_1, hud_player_1)
	
	#Connecting the siganl to handle victory
	enemy_manager.all_enemy_dead.connect(_on_all_enemies_dead)
	
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("player_2_join"):
		add_player_2()

func create_player(position : Vector3, id : int, direction: Vector2, color : Color) -> Player:
	var player : Player = PLAYER_SCENE.instantiate()
	player.player_id = id
	player.player_color = color
	players_container.add_child(player)
	#Saving spawn data
	players_spawn_data[player] = {"spawn_position" : position, "facing_direction": direction}
	player.spawn(position, direction)
	return player

func _prepare_player_for_game(player : Player, hud : Hud) -> void :
	#Connecting signals
	player.lost_hp.connect(_on_player_lost_hp)
	player.dead.connect(_on_player_dead)
	#Setting up misc
	bomb_manager.setup(player)
	hud_manager.setup(player, hud)
	camera.add_node_to_follow(player)

### Add a second player to the game if they haven't already joined.
func add_player_2() -> void:
	var player_2_joined : bool = players_spawn_data.size() == 2
	if player_2_joined: 
		return
	var player_2 : Player = create_player(player_2_spawn.position, 2, Vector2.LEFT, PLAYER_2_COLOR)
	_prepare_player_for_game(player_2, hud_player_2)
	
### Called when a player loses one hp
func _on_player_lost_hp(player : Player) -> void :
	if player.is_alive():
		#Waiting to respawn
		await get_tree().create_timer(RESPAWN_TIMER).timeout
		player.respawn(players_spawn_data[player]["spawn_position"],players_spawn_data[player]["facing_direction"])		

### Called when a player dies, check if we can show game over or not
func _on_player_dead(player : Player) -> void:
	#Stop tracking player with camera
	camera.remove_node_to_follow(player)
	hud_manager.hide_hud(player)
	#Checking if any player is still alive
	if player_alive_remaining():
		return
	#No more player remaining
	_game_over()

### Check if there is at least one player alive remaining in game
func player_alive_remaining()-> bool:
	#Checking if there are other players remaining
	for player in players_spawn_data:
		if player.is_alive():
			return true
	return false
	
func _on_all_enemies_dead() -> void:
	_victory()
	
func _game_over() -> void:
	get_tree().call_deferred("change_scene_to_file","res://src/ui/screens/game_over.tscn")

func _victory() -> void:
	get_tree().call_deferred("change_scene_to_file","res://src/ui/screens/victory.tscn")
