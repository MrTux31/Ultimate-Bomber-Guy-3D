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
func place_bomb(to_position: Vector3) -> void:
	visible = true
	global_position = to_position
	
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
		place_bomb(Vector3(0, 0, 0))
