class_name Bonus
extends Node3D
@onready var mesh_instance : MeshInstance3D = $MeshInstance3D
enum Type { BOMB_COUNT, BOMB_RANGE }

@export var bonus_type: Type = Type.BOMB_COUNT

signal collected(player : Player, bonus_type: Bonus.Type)

func _ready() -> void:
	mesh_instance.mesh = mesh_instance.mesh.duplicate()
	mesh_instance.mesh.material = mesh_instance.mesh.material.duplicate()

func set_type(from_bonus_type: Type) -> void:
	if from_bonus_type == Type.BOMB_COUNT:
		mesh_instance.mesh.material.albedo_color = Color(1,1,0,1)
	if from_bonus_type == Type.BOMB_RANGE:
		mesh_instance.mesh.material.albedo_color = Color(1.0, 0.0, 0.0, 1.0)
	self.bonus_type = from_bonus_type
		
func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("Player") : 
		var player : Player = body as Player
		emit_signal("collected", player,  bonus_type)
		queue_free()
