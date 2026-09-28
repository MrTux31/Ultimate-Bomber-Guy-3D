class_name EnemyManager
extends Node

@export var enemy_scene: PackedScene
@export var enemy_count: int = 5
@export var ENEMY_DAMAGE: int = 1

@onready var grid_manager: GridManager = get_tree().current_scene.get_node("Map")

func _ready() -> void:
	await get_tree().process_frame
	place_enemies()


func place_enemies() -> void:
	var available_cells: Array[Vector2i] = []

	# Chercher toutes les cases libres
	for x in range(1, grid_manager.grid_width - 1):
		for z in range(1, grid_manager.grid_height - 1):
			if grid_manager.is_free(x, z):
				available_cells.append(Vector2i(x, z))

	enemy_count = min(enemy_count, available_cells.size())

	# Choisir des cases aléatoires
	for i in range(enemy_count):
		var index := randi_range(0, available_cells.size() - 1)
		var cell := available_cells[index]

		available_cells.remove_at(index)

		spawn_enemy(cell)


func spawn_enemy(cell: Vector2i) -> void:
	var enemy := enemy_scene.instantiate()
	add_child(enemy)
	enemy.body_touched.connect(_on_enemy_body_touched)

	enemy.global_position = grid_manager.grid_to_world(
		cell.x,
		cell.y
	)
	
func _on_enemy_body_touched(body : Node3D) -> void:
	if body.is_in_group("Player"):
		var player = body as Player
		if player:
			player.take_damage(ENEMY_DAMAGE)
			
