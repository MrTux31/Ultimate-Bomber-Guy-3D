class_name Bomb
extends Node3D

const TIMER_BEFORE_EXPLODE: float = 1.0
const TIMER_ANIMATION_EXPLOSION: float = 1.0
const TIMER_REMAINING_AFTER_EXPLODED: float = 0.5
const OFFSET_PROJECTIONS_MESH: float = 0.1

enum State { READY, COUNTDOW, ROLLING, DETONATING, EXPLODING }

@onready var references: Dictionary = {
	Vector3.FORWARD: {
		"collision": $Projections/Area/AxisZNegativeCollision,
		"mesh": $Projections/Meshs/AxisZNegativeMesh,
		"raycast": $Projections/RayCasts/ZAxisNegativeRayCast
	},
	Vector3.RIGHT: {
		"collision": $Projections/Area/AxisXPositiveCollision,
		"mesh": $Projections/Meshs/AxisXPositiveMesh,
		"raycast": $Projections/RayCasts/XAxisPositiveRayCast
	},
	Vector3.LEFT: {
		"collision": $Projections/Area/AxisXNegativeCollision,
		"mesh": $Projections/Meshs/AxisXNegativeMesh,
		"raycast": $Projections/RayCasts/XAxisNegativeRayCast
	},
	Vector3.BACK: {
		"collision": $Projections/Area/AxisZPositiveCollision,
		"mesh": $Projections/Meshs/AxisZPositiveMesh,
		"raycast": $Projections/RayCasts/ZAxisPositiveRayCast
	},
}

@onready var mesh: MeshInstance3D = $BombMesh
@onready var mesh2: MeshInstance3D = $BombMesh/BombMesh2

@onready var projections: Node3D = $Projections
@onready var projectionsArea: Area3D = $Projections/Area
@onready var raycasts: Node3D = $Projections/RayCasts

@onready var kicking_raycast: RayCast3D = $Kicking

@onready var animation_detonate: AnimationPlayer = $Detonate
@onready var animation_roll: AnimationPlayer = $Roll
@onready var explosion_sound: AudioStreamPlayer3D = $ExplosionSound
@onready var particle_smoke: CPUParticles3D = $Smoke

signal body_touched(body : Node3D)
signal exploded(bomb : Bomb)

var state: State = State.READY
var explosion_radius: int = 1

# -------------------------------------------------------------------
# SETUP
# -------------------------------------------------------------------

func _ready() -> void:
	_setup_bomb_meshes()
	_reset_bomb()

func _setup_bomb_meshes() -> void:
	mesh.mesh = mesh.mesh.duplicate()
	mesh.mesh.material = mesh.mesh.material.duplicate()
	
	mesh2.mesh = mesh2.mesh.duplicate()
	mesh2.mesh.material = mesh2.mesh.material.duplicate()
	
	mesh.mesh.material.albedo_color = Color.BLACK
	mesh2.mesh.material.albedo_color = Color.BLACK

func _reset_bomb() -> void:
	state = State.READY
	
	mesh.visible = true
	projections.visible = false
	projectionsArea.monitoring = false
	visible = false


# -------------------------------------------------------------------
# LIFECYCLE
# -------------------------------------------------------------------

func place_bomb(to_position: Vector3, radius: int = 1) -> void:
	if state != State.READY:
		return
	
	explosion_radius = max(radius, 1)
	global_position = to_position
	
	visible = true
	state = State.COUNTDOW
	
	_set_explosion_raycast_range()
	await start_countdown()

func start_countdown() -> void:
	await get_tree().create_timer(TIMER_BEFORE_EXPLODE).timeout
	
	# La bombe peut avoir été kick pendant le compte à rebours
	if state != State.COUNTDOW:
		return
	
	detonate()

func detonate() -> void:
	if state != State.COUNTDOW:
		return
	
	state = State.DETONATING
	
	animation_detonate.play("Detonate")
	await animation_detonate.animation_finished
	
	explode()


# -------------------------------------------------------------------
# KICK
# -------------------------------------------------------------------

func kick(direction: Vector3) -> void:
	if state != State.COUNTDOW:
		return
	
	if direction.is_zero_approx():
		return
	
	direction = direction.normalized()
	
	# On vérouille immédiatement la bombe
	state = State.ROLLING
	
	await start_kick(direction)

func start_kick(direction: Vector3) -> void:
	var target_position: Vector3 = find_kick_target(direction)
	
	_play_roll_animation(direction)
	
	var distance: float = global_position.distance_to(target_position)
	const ROLL_SPEED: float = 5.0
	var duration: float = distance / ROLL_SPEED
	
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_LINEAR)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "global_position", target_position, duration)
	
	await tween.finished
	
	explode()

func find_kick_target(direction: Vector3) -> Vector3:
	kicking_raycast.target_position = direction * 999.0
	kicking_raycast.force_raycast_update()
	
	if not kicking_raycast.is_colliding():
		return global_position
	
	var collision_point: Vector3 = kicking_raycast.get_collision_point()
	
	# Le centre de la bombe doit rester juste avant le bloc
	return collision_point - direction * 0.5

func _play_roll_animation(direction: Vector3) -> void:
	if direction == Vector3.RIGHT:
		animation_roll.play("RollRight")
	elif direction == Vector3.LEFT:
		animation_roll.play("RollLeft")
	elif direction == Vector3.BACK:
		animation_roll.play("RollBack")
	elif direction == Vector3.FORWARD:
		animation_roll.play("RollForward")


# -------------------------------------------------------------------
# EXPLOSION
# -------------------------------------------------------------------

func explode() -> void:
	if state == State.EXPLODING:
		return
	
	state = State.EXPLODING
	
	animation_detonate.stop()
	mesh.visible = false
	
	explosion_sound.play()
	particle_smoke.emitting = true
	
	projections.visible = true
	projectionsArea.monitoring = true
	
	for direction in references:
		var explosion_length: int = _get_explosion_length(direction)
		
		_update_explosion_projection(direction, explosion_length)
		
	await get_tree().create_timer(TIMER_REMAINING_AFTER_EXPLODED).timeout
	
	exploded.emit(self)
	
	queue_free()

func _get_explosion_length(direction: Vector3) -> int:
	var raycast: RayCast3D = references[direction]["raycast"]
	raycast.force_raycast_update()
	
	if not raycast.is_colliding():
		return explosion_radius
	
	var collision_point: Vector3 = raycast.get_collision_point()
	var distance: float = global_position.distance_to(collision_point)
	var length: int = floori(distance)
	
	return clampi(length, 0, explosion_radius)

func _update_explosion_projection(direction: Vector3, unit: int) -> void:
	var collision: CollisionShape3D = references[direction]["collision"]
	var explosion_mesh: MeshInstance3D = references[direction]["mesh"]
	
	unit = max(unit, 1)
	
	_update_explosion_collision(collision, direction, unit)
	_update_explosion_mesh(explosion_mesh, direction, unit)

func _update_explosion_collision(collision: CollisionShape3D, direction: Vector3, unit: int) -> void:
	collision.shape.size = (
		Vector3(0.9, 1.0, 0.9)
		+ abs(direction) * (unit - 1)
	)
	
	collision.position = (
		direction * ((1.0 + unit) / 2.0)
	)

func _update_explosion_mesh(explosion_mesh: MeshInstance3D, direction: Vector3, unit: int) -> void:
	explosion_mesh.mesh.size = (
		Vector3(1.0, 0.9, 1.0)
		+ abs(direction) * (unit - 1)
		#- Vector3(OFFSET_PROJECTIONS_MESH, 0.0, OFFSET_PROJECTIONS_MESH)
	)
	
	explosion_mesh.position = (
		direction * ((1.0 + unit) / 2.0)
	)


# -------------------------------------------------------------------
# EXPLOSION RAYCASTS
# -------------------------------------------------------------------

func _set_explosion_raycast_range() -> void:
	for direction in references:
		var raycast: RayCast3D = references[direction]["raycast"]
		raycast.target_position = direction * explosion_radius


# -------------------------------------------------------------------
# SIGNALS
# -------------------------------------------------------------------

func _on_area_body_entered(body: Node3D) -> void:
	body_touched.emit(body)
