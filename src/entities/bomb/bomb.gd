class_name Bomb
extends Node3D

const TIMER_BEFORE_EXPLODE: float = 1.0
const TIMER_ANIMTION_EXPLOSION: float = 1.0
const TIMER_REMAINING_AFTER_EXPLODED: float = 1.0

@onready var mesh: MeshInstance3D = $BombMesh
@onready var mesh2: MeshInstance3D = $BombMesh/BombMesh2
@onready var projections: Node3D = $Projections
@onready var projectionsArea: Area3D = $Projections/ProjectionsArea
@onready var animationPlayer: AnimationPlayer = $AnimationPlayer

signal body_touched(body : Node3D)
signal exploded(bomb : Bomb)

func _ready() -> void:
	mesh.mesh.material.albedo_color = Color.BLACK
	mesh2.mesh.material.albedo_color = Color.BLACK
	
	mesh.mesh = mesh.mesh.duplicate()
	mesh.mesh.material = mesh.mesh.material.duplicate()
	mesh2.mesh = mesh2.mesh.duplicate()
	mesh2.mesh.material = mesh2.mesh.material.duplicate()
	
	mesh.visible = true
	enable_collision_explosion(false)
	visible = false

# Permet de placer une bomboe à une position dans un espace véctorielle 3D
func place_bomb(to_position: Vector3, rayon: int = 1) -> void:
	visible = true
	global_position = to_position
	
	set_radius(rayon)
	
	await get_tree().create_timer(TIMER_BEFORE_EXPLODE).timeout
	
	explode()

# Fait exploser la bombe
func explode() -> void:
	animationPlayer.play("Detonate")
	await animationPlayer.animation_finished
	
	mesh.visible = false
	
	enable_collision_explosion(true)
	await get_tree().create_timer(TIMER_REMAINING_AFTER_EXPLODED).timeout
	emit_signal("exploded", self)
	queue_free()

# Définit le rayon d'explosion
func set_radius(rayon: int) -> void:
	var leftCollision: CollisionShape3D = projectionsArea.find_child("LeftCollision") as CollisionShape3D
	var rightCollision: CollisionShape3D = projectionsArea.find_child("RightCollision") as CollisionShape3D
	var topCollision: CollisionShape3D = projectionsArea.find_child("TopCollision") as CollisionShape3D
	var bottomCollision: CollisionShape3D = projectionsArea.find_child("BottomCollision") as CollisionShape3D
	
	var leftMesh: MeshInstance3D = projections.find_child("LeftMesh") as MeshInstance3D
	var rightMesh: MeshInstance3D = projections.find_child("RightMesh") as MeshInstance3D
	var topMesh: MeshInstance3D = projections.find_child("TopMesh") as MeshInstance3D
	var bottomMesh: MeshInstance3D = projections.find_child("BottomMesh") as MeshInstance3D
	
	leftCollision.shape.size *= Vector3(rayon, 0, 0)
	leftCollision.position *= Vector3((1 + rayon) / 2.0, 0, 0)
	leftMesh.scale *= Vector3(rayon, 1, 1)
	leftMesh.position *= Vector3((1 + rayon) / 2.0, 0, 0)
	
	rightCollision.shape.size *= Vector3(rayon, 0, 0)
	rightCollision.position *= Vector3((1 + rayon) / 2.0, 0, 0)
	rightMesh.scale *= Vector3(rayon, 1, 1)
	rightMesh.position *= Vector3((1 + rayon) / 2.0, 0, 0)
	
	topCollision.shape.size *= Vector3(0, 0, rayon)
	topCollision.position *= Vector3(0, 0, (1 + rayon) / 2.0)
	topMesh.scale *= Vector3(1, 1, rayon)
	topMesh.position *= Vector3(0, 0, (1 + rayon) / 2.0)
	
	bottomCollision.shape.size *= Vector3(0, 0, rayon)
	bottomCollision.position *= Vector3(0, 0, (1 + rayon) / 2.0)
	bottomMesh.scale *= Vector3(1, 1, rayon)
	bottomMesh.position *= Vector3(0, 0, (1 + rayon) / 2.0)

# Choisir quand la hitbox est activée ou non
func enable_collision_explosion(value: bool) -> void:
	projections.visible = value
	projectionsArea.monitoring = value

# Détecte une collision avec un objet
func _on_projections_body_body_entered(body: Node3D) -> void:
	body_touched.emit(body)
