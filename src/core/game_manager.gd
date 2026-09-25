extends Node
@onready var bombs_container = $"../Bombs"
@onready var camera = $"../Camera3D"
@onready var map = $"../Map"
@onready var players_container = $"../Players"

const PLAYER_SCENE : PackedScene = preload("res://src/entities/player/player.tscn")
const BOMB_SCENE : PackedScene = preload("res://src/entities/bomb/bomb.tscn")
const CELLS_BETWEEN_PLAYER_AND_BOMB : int = 1
@onready var spawns = [$"../Players/spawns/spawn1", $"../Players/spawns/spawn2"]


var grid = []

func _ready() -> void:
	
	#Adding player to the container
	var current_player : Player = PLAYER_SCENE.instantiate()
	players_container.add_child(current_player)
	#Getting a spawn marker
	var spawn_marker : Marker3D = spawns[0]
	#Place the player
	current_player.spawn(spawn_marker.position)
	#Connecting the bomb signal
	current_player.bomb_requested.connect(_on_player_bomb_requested)
	
	#Setup the camera to follow the player
	camera.setup(current_player)
		
		
func _on_player_bomb_requested(player : Player):
	var player_coords_on_grid : Vector2 = map.world_to_grid(player.global_position)
	var bomb_coords_on_grid : Vector2 = (player_coords_on_grid + player.facing_direction * CELLS_BETWEEN_PLAYER_AND_BOMB)
	#If we can put the bomb
	if map.is_free(bomb_coords_on_grid.x, bomb_coords_on_grid.y):
		#Add bomb in container
		var bomb : Bomb  = BOMB_SCENE.instantiate()
		bombs_container.add_child(bomb)
		bomb.body_touched.connect(_on_bomb_body_touched)
		#Placing the bomb using the coords of the grid and adjusting with the offset
		bomb.place_bomb(map.grid_to_world(int(bomb_coords_on_grid.x),int(bomb_coords_on_grid.y)))		 
	
		
func _on_bomb_body_touched(body_name: String, group: Array[StringName]) -> void:
	print("Touché : ", body_name)
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
