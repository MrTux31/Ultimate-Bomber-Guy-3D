class_name Bonus
extends Node3D

enum Type { BOMB_COUNT, BOMB_RANGE }

@export var bonus_type: Type = Type.BOMB_COUNT

signal collected(player : Player, bonus_type: Bonus.Type)


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("Player") : 
		var player : Player = body as Player
		emit_signal("collected", player,  bonus_type)
		queue_free()
