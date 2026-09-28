extends Node

@onready var bombs_container = $"../../Bombs"
@onready var map = $"../../Map"

signal wall_destroyed(grid_position: Vector2)

const BOMB_SCENE : PackedScene = preload("res://src/entities/bomb/bomb.tscn")
const BOMB_DAMAGE = 1 #Affects -1 HP to the player
const CELLS_BETWEEN_PLAYER_AND_BOMB : int = 1 #The bomb will be dropped 1 cell after the player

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
	
		
func _on_bomb_body_touched(body : Node3D) -> void:
	if body.is_in_group("Player"):
		var player = body as Player
		if player:
			player.take_damage(BOMB_DAMAGE)
	if body and body.is_in_group("Enemy"):
		body.kill()
		
	if body.is_in_group("DestructibleWall"):
		var brick = body as DestructibleWall
		if brick:
			var brick_position : Vector2 = map.world_to_grid(brick.global_position) 
			brick.destroy()
			#Free the case of the brick on the grid
			map.free_case(brick_position.x, brick_position.y)
			wall_destroyed.emit(brick_position)
