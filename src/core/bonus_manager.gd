extends Node

signal bonus_collected(bonus_type: Bonus.Type)

@onready var bonuses_container = $"../../Bonus"
@onready var map = $"../../Map"

const BONUS_SCENE : PackedScene = preload("res://src/entities/bonus/bonus.tscn")

func _on_bomb_manager_wall_destroyed(grid_position: Vector2) -> void:
	if randi_range(1,100) > 50:
		spawn_bonus(grid_position)

func spawn_bonus(grid_position: Vector2) -> void:
	var bonus : Bonus = BONUS_SCENE.instantiate()
	bonus.bonus_type = Bonus.Type.BOMB_COUNT if randf() < 0.5 else Bonus.Type.BOMB_RANGE
	bonus.collected.connect(_on_bonus_collected)
	bonuses_container.add_child(bonus)
	bonus.position = map.grid_to_world(int(grid_position.x), int(grid_position.y))

func _on_bonus_collected(bonus_type: Bonus.Type) -> void:
	bonus_collected.emit(bonus_type)
