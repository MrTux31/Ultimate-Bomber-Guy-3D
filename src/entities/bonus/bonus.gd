class_name Bonus
extends Node3D
@onready var mesh_instance : MeshInstance3D = $MeshInstance3D
@onready var light: OmniLight3D = $OmniLight3D
@onready var particle: CPUParticles3D = $CPUParticles3D
@onready var bonus_collected : AudioStreamPlayer3D = $BonusCollectedSound

enum Type { BOMB_COUNT, BOMB_RANGE }

@export var bonus_type: Type = Type.BOMB_COUNT


const PULSE_SPEED := 3.0
const MIN_SCALE := 0.9
const MAX_SCALE := 1.15
const MIN_ENERGY := 0.8
const MAX_ENERGY := 2.0

var pulse_time := 0.0
var bonus_color := Color.WHITE

signal collected(player : Player, bonus_type: Bonus.Type)

func _ready() -> void:
	mesh_instance.mesh = mesh_instance.mesh.duplicate()
	mesh_instance.mesh.material = mesh_instance.mesh.material.duplicate()
	
func _process(delta: float) -> void:
	pulse_time += delta * PULSE_SPEED

	var pulse := (sin(pulse_time) + 1.0) / 2.0

	var scale_value = lerp(MIN_SCALE, MAX_SCALE, pulse)
	scale = Vector3.ONE * scale_value

	light.light_energy = lerp(MIN_ENERGY, MAX_ENERGY, pulse)


func set_type(from_bonus_type: Type) -> void:
	if from_bonus_type == Type.BOMB_COUNT:
		bonus_color = Color(1, 1, 0, 1)
		
	if from_bonus_type == Type.BOMB_RANGE:
		bonus_color = Color(0.804, 0.002, 0.995, 1.0)
		
	mesh_instance.mesh.material.albedo_color = bonus_color
	particle.mesh.material.albedo_color = bonus_color
	light.light_color = bonus_color
	self.bonus_type = from_bonus_type
		
func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("Player") : 
		var player : Player = body as Player
		emit_signal("collected", player,  bonus_type)
		_hide_bonus(true)
		bonus_collected.play()
		await bonus_collected.finished
		queue_free()


func _hide_bonus(value : bool) -> void :
	if value:
		hide()
		#Disable collision
		$CollisionShape3D.set_deferred("disabled", true)	
	else:
		show()
		$CollisionShape3D.set_deferred("disabled", false)
