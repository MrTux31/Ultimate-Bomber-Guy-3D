class_name GridManager
extends Node

@export var grid_width: int = 15
@export var grid_height: int = 13
@export var SIZE_SPAWN_VOID: int = 4

const WALL_SCENE := preload("res://src/environment/blocks/IndestructibleWall.tscn")
const OFFSET: Vector3 = Vector3(0.5, 0.0, 0.5)
const WALL_UNBREAKABLE := preload("res://src/environment/blocks/IndestructibleWall.tscn")
const WALL_BREAKABLE := preload("res://src/environment/blocks/DesctructibleWall.tscn")

#Signal emitted when a brick is destroyed
signal wall_destroyed(wall : DestructibleWall) 

var grid: Array = []

func _ready() -> void:
	for i in range(grid_width): 
		var row : Array[bool] = []
		grid.append(row)
	for i in range(grid_width):
		for j in range(grid_height):
			grid[i].append(true)	
	
	generate_border()
	generate_pillars()
	generate_destructible_wall()
	
func generate_border() -> void:
	for x in range(grid_width):
		for z in range(grid_height):
			if x == 0 or x == grid_width - 1 or z == 0 or z == grid_height - 1:
				grid[x][z] = false
				place_wall(x, z)

func generate_pillars() -> void:
	for x in range(1, grid_width - 1):
		for z in range(1, grid_height - 1):
			if x % 2 == 0 and z % 2 == 0:
				grid[x][z] = false
				place_wall(x, z)
				
func is_in_spawn_zone(x: int, z: int) -> bool:
	if x <= SIZE_SPAWN_VOID and z <= SIZE_SPAWN_VOID:
		return true
	if x >= grid_width - 1 - SIZE_SPAWN_VOID and z >= grid_height - 1 - SIZE_SPAWN_VOID:
		return true
	return false

func generate_destructible_wall() -> void:
	for x in range(1, grid_width - 1):
		for z in range(1, grid_height - 1):
			if is_free(x, z) and not is_in_spawn_zone(x, z) and randi_range(0, 100) > 66:
				grid[x][z] = false
				place_breakable_wall(x, z)

func place_breakable_wall(x: int, z: int) -> void:
	var wall := WALL_BREAKABLE.instantiate()
	add_child(wall)
	wall.destroyed.connect(_on_destructible_wall_destroyed)
	wall.position = grid_to_world(x, z)

func place_wall(x: int, z: int) -> void:
	var wall := WALL_UNBREAKABLE.instantiate()
	add_child(wall)
	wall.position = grid_to_world(x, z)

func grid_to_world(x: int, z: int) -> Vector3:
	return Vector3(x, 1, z) + OFFSET

func world_to_grid(from_position : Vector3):
	var x = int(floor(from_position.x))
	var y = int(floor(from_position.z))
	
	return Vector2(x, y)

func is_free(x: int, z: int) -> bool :
	if x < 0 or x >= grid_width or z < 0 or z >= grid_height :
		return false
	return grid[x][z]


func free_case(x: int, y: int) -> void:
	if x < 0 or x >= grid_width or y < 0 or y >= grid_height :
		return
	grid[x][y] = true
	
func _on_destructible_wall_destroyed(wall : DestructibleWall) -> void:
	wall_destroyed.emit(wall)
	
