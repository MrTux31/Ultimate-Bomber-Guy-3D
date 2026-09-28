class_name Bonus
extends Node3D

enum Type { BOMB_COUNT, BOMB_RANGE }

@export var bonus_type: Type = Type.BOMB_COUNT
const PICKUP_DISTANCE: float = 0.7

signal collected(bonus_type: Bonus.Type)

func _physics_process(delta: float) -> void:
	for player in get_tree().get_nodes_in_group("Player"):
		if global_position.distance_to(player.global_position) < PICKUP_DISTANCE:
			collected.emit(bonus_type)
			queue_free()
			return
