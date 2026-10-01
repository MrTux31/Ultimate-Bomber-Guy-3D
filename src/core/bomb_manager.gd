extends Node

@onready var map = $"../../Map"


const BOMB_SCENE : PackedScene = preload("res://src/entities/bomb/bomb.tscn")
const BOMB_DAMAGE = 1 #Affects -1 HP to the player
const CELLS_BETWEEN_PLAYER_AND_BOMB : int = 1 #The bomb will be dropped 1 cell after the player

#Keeps track of the bombs the player has placed to prevent them from placing too many at once.
var active_bombs_for_player : Dictionary[Player, Array] = {}

func setup(player: Player):
	player.bomb_requested.connect(_on_player_bomb_requested)
	player.request_kick.connect(_on_player_kick_requested)


func _on_player_bomb_requested(player : Player):
	#Only put the bomb if the limit of bombs put at the same time has not been reached
	if _is_player_allowed_to_put_bomb(player):
		var player_coords_on_grid : Vector2 = map.world_to_grid(player.global_position)
		var bomb_coords_on_grid : Vector2 = (player_coords_on_grid + player.facing_direction * CELLS_BETWEEN_PLAYER_AND_BOMB)
		#If we can put the bomb
		if map.is_free(bomb_coords_on_grid.x, bomb_coords_on_grid.y):
			var bomb : Bomb = create_bomb()
			#Placing the bomb using the coords of the grid and adjusting with the offset
			bomb.place_bomb(map.grid_to_world(int(bomb_coords_on_grid.x),int(bomb_coords_on_grid.y)), player.bomb_range)
			#Keep in memory the player who put the bomb
			_register_bomb_for_player(player, bomb)
	
func _on_player_kick_requested(player: Player) -> void:
	if not player.kick_target:
		return
	
	var bomb = player.kick_target.get_parent() as Bomb
	if not bomb:
		return
	
	var kick_direction := Vector3(player.facing_direction.x, 0, player.facing_direction.y)	
	bomb.kick(kick_direction)


### Creates a bomb and connect it's signals
func create_bomb() -> Bomb:
	#Add bomb in container
	var bomb : Bomb  = BOMB_SCENE.instantiate()
	add_child(bomb)
	bomb.body_touched.connect(_on_bomb_body_touched)
	bomb.exploded.connect(_on_bomb_exploded)
	return bomb
	
	
### Called when a bomb touches a body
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
		
## Called when a bomb has exploded, removing it from the memory so the player can put an other one
func _on_bomb_exploded(bomb : Bomb) -> void:
	for player in active_bombs_for_player:
		var bomb_list : Array = active_bombs_for_player[player]
		bomb_list = bomb_list as Array[Bomb]
		if bomb in bomb_list:
			bomb_list.erase(bomb)

### Check that the player has not reached their maximum number of simultaneously placed bombs.
func _is_player_allowed_to_put_bomb(player : Player) -> bool :
	if active_bombs_for_player.has(player):
		return active_bombs_for_player[player].size() < player.bomb_capacity
	return true

func _register_bomb_for_player(player : Player , bomb : Bomb) -> void : 
	if not active_bombs_for_player.has(player):
		active_bombs_for_player[player] = []
	active_bombs_for_player[player].append(bomb)
			
