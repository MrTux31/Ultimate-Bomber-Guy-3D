extends Node

signal bonus_collected(bonus_type: Bonus.Type)

@onready var map = $"../../Map"

const BONUS_SCENE : PackedScene = preload("res://src/entities/bonus/bonus.tscn")
#Spawn rate of a bonus in percent
const BONUS_SPAWN_RATE : int = 50

func _ready() -> void:
	map.connect("wall_destroyed", _on_wall_destroyed)

### Spawns a bonus at the location of the destroyed wall based on a certain percentage.
func _on_wall_destroyed(wall : DestructibleWall) -> void:
	var wall_grid_position: Vector2 = map.world_to_grid(wall.global_position)
	if randi_range(1,100) > 100-BONUS_SPAWN_RATE:
		spawn_bonus(wall_grid_position)

func spawn_bonus(grid_position: Vector2) -> void:
	var bonus : Bonus = BONUS_SCENE.instantiate()
	bonus.bonus_type = Bonus.Type.BOMB_COUNT if randf() < 0.5 else Bonus.Type.BOMB_RANGE
	bonus.collected.connect(_on_bonus_collected)
	add_child(bonus)
	bonus.position = map.grid_to_world(int(grid_position.x), int(grid_position.y))

func _on_bonus_collected(player : Player, bonus_type: Bonus.Type, ) -> void:
	#The player get one extra bomb
	if bonus_type == Bonus.Type.BOMB_COUNT:
		player.max_bombs += 1
		print("Bomb suplémentaire")
	if bonus_type == Bonus.Type.BOMB_RANGE:
		player.bomb_range += 1
		print("Range supplémentaire")
