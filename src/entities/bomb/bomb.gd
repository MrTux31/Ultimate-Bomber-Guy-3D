class_name Bomb
extends Node3D

const TIMER_BEFORE_EXPLODE: float = 1.0
const TIMER_ANIMTION_EXPLOSION: float = 1.0
const TIMER_REMAINING_AFTER_EXPLODED: float = 0.5
const OFFSET_PROJECTIONS_MESH: float = 0.1

@onready var references: Dictionary = {
	Vector3.RIGHT: [ # + X
		$Projections/Area/AxisXPositiveCollision,
		$Projections/Meshs/AxisXPositiveMesh,
		$Projections/RayCasts/XAxisPositiveRayCast
	],
	Vector3.LEFT: [ # - X
		$Projections/Area/AxisXNegativeCollision,
		$Projections/Meshs/AxisXNegativeMesh,
		$Projections/RayCasts/XAxisNegativeRayCast
	],
	Vector3.BACK: [ # + Z
		$Projections/Area/AxisZPositiveCollision,
		$Projections/Meshs/AxisZPositiveMesh,
		$Projections/RayCasts/ZAxisPositiveRayCast
	],
	Vector3.FORWARD: [ # - Z
		$Projections/Area/AxisZNegativeCollision,
		$Projections/Meshs/AxisZNegativeMesh,
		$Projections/RayCasts/ZAxisNegativeRayCast
	]
}

@onready var mesh: MeshInstance3D = $BombMesh
@onready var mesh2: MeshInstance3D = $BombMesh/BombMesh2

@onready var projections: Node3D = $Projections
@onready var projectionsArea: Area3D = $Projections/Area
@onready var raycasts: Node3D = $Projections/RayCasts

@onready var animationPlayer: AnimationPlayer = $AnimationPlayer

signal body_touched(body : Node3D)
signal exploded(bomb : Bomb)

var rayon: int = 1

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
func place_bomb(to_position: Vector3, r: int = 1) -> void:
	rayon = r
	visible = true
	global_position = to_position
	
	set_radius()
	
	await get_tree().create_timer(TIMER_BEFORE_EXPLODE).timeout
	
	explode()

# Fait exploser la bombe
func explode() -> void:
	animationPlayer.play("Detonate")
	await animationPlayer.animation_finished
	
	mesh.visible = false
	
	enable_collision_explosion(true)
	
	for dir in references:
		update_collision(references[dir][0], dir, rayon)
		update_mesh(references[dir][1], dir, rayon)
	
	for raycast: RayCast3D in raycasts.get_children():
		if raycast.is_colliding():
			var distance_to_collision: int = floor(global_position).distance_to(floor(raycast.get_collision_point()))
			var direction_to_collision: Vector3 = (raycast.get_collision_point() - global_position).normalized()
			update_collision(references[direction_to_collision][0], direction_to_collision, distance_to_collision)
			update_mesh(references[direction_to_collision][1], direction_to_collision, distance_to_collision)
	
	for dir in references:
		references[dir][1].mesh.size -= Vector3(0.01, 0.0, 0.01)
	
	
	await get_tree().create_timer(TIMER_REMAINING_AFTER_EXPLODED).timeout
	emit_signal("exploded", self)
	
	for dir in references:
		reset_collision(references[dir][0])
		reset_mesh(references[dir][1])
	
	queue_free()

# Définit le rayon d'explosion
func set_radius() -> void:
	for raycast: RayCast3D in raycasts.get_children():
		raycast.target_position *= rayon

# Met à jour la taille de la mesh
func update_mesh(mesh_instance: MeshInstance3D, direction: Vector3, unit: int) -> void:
	unit = max(unit, 1)
	mesh_instance.mesh.size = Vector3(1.0, 0.9, 1.0) + (abs(direction) * (unit - 1))
	mesh_instance.position = direction * ((1 + unit) / 2.0)

# Reset la taille d'une mesh
func reset_mesh(mesh_instance: MeshInstance3D) -> void:
	mesh_instance.mesh.size = Vector3(1.0, 0.9, 1.0)
	mesh_instance.position = mesh_instance.position.normalized()

# Met à jour la taille de la collision
func update_collision(collision: CollisionShape3D, direction: Vector3, unit: int) -> void:
	unit = max(unit, 1)
	collision.shape.size = Vector3(0.9, 1.0, 0.9) + (abs(direction) * (unit - 1))
	collision.position = direction * ((1 + unit) / 2.0)

# Reset la taille d'une collision
func reset_collision(collision: CollisionShape3D) -> void:
	collision.shape.size = Vector3(0.9, 1.0, 0.9)
	collision.position = collision.position.normalized()

# Choisir quand la hitbox est activée ou non
func enable_collision_explosion(value: bool) -> void:
	projections.visible = value
	projectionsArea.monitoring = value

# Détecte une collision avec un objet
func _on_projections_body_body_entered(body: Node3D) -> void:
	body_touched.emit(body)
