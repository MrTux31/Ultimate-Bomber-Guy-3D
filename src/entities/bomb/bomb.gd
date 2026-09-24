extends Node3D

const TIMER_BEFORE_EXPLODE: float = 1.0
const TIMER_ANIMTION_EXPLOSION: float = 2.0
const TIMER_REMAINING_AFTER_EXPLODED: float = 2.0

@onready var mesh: MeshInstance3D = $BombMesh
@onready var projections: Node3D = $Projections
@onready var projectionsArea: Area3D = $Projections/ProjectionsArea

func _ready() -> void:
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
	var tween := create_tween()
	tween.tween_property(mesh.mesh.material, "albedo_color", Color.WHITE, TIMER_ANIMTION_EXPLOSION)
	await tween.finished
	
	enable_collision_explosion(true)
	await get_tree().create_timer(TIMER_REMAINING_AFTER_EXPLODED).timeout
	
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

# Détecte une collision avec un objet et affiche son nom (pour l'instant)
func _on_projections_body_body_entered(body: Node3D) -> void:
	print("-- Explosion d'une bombe --")
	print("Corps détecté: ", body.name)
	print("Collision Layer du corps: ", body.collision_layer)
	print("---------------------------")

# DEBUG
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		place_bomb(Vector3(0, 0, 0), 3)
