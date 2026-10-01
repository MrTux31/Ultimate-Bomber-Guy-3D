extends CharacterBody3D

const SPEED = 2.5
const KNOCKBACK_FORCE = 8.0
const KNOCKBACK_UP = 10.0
const ROTATION_FORCE = 10.0

const CELL_SIZE := 1.0

var direction := Vector3.ZERO
var vivant := true
var distance_parcourue := 0.0
var rotation_velocity := Vector3.ZERO
var rigid_body 
var temps_stop := 0.0

signal body_touched(body : Node3D)

signal enemy_dead(body : Node3D)

@onready var grid_manager: GridManager = get_tree().current_scene.get_node("Map")

func _ready() -> void:
	global_position.x = round(global_position.x)
	global_position.z = round(global_position.z)

func _physics_process(delta: float) -> void:
	# Gravité
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	if vivant:
		if Input.is_key_pressed(KEY_X):
			kill()
			return
			
		if temps_stop > 0:
			temps_stop -= delta
			velocity.x = 0
			velocity.z = 0
		else:
			# Distance parcourue pendant cette frame
			distance_parcourue += SPEED * delta

			# Une case parcourue
			if distance_parcourue >= CELL_SIZE:
				distance_parcourue -= CELL_SIZE
				choisir_direction()

			# Déplacement
			velocity.x = direction.x * SPEED
			velocity.z = direction.z * SPEED

		move_and_slide()
	
func choisir_direction() -> void:
	var directions := [
		Vector3.LEFT,
		Vector3.RIGHT,
		Vector3.FORWARD,
		Vector3.BACK,
		Vector3.ZERO
	]

	var directions_disponibles := []
	
	var x := roundi(global_position.x)
	var z := roundi(global_position.z)

	for dir in directions:
		if dir == Vector3.ZERO:
			directions_disponibles.append(dir)
			continue
			
		var next_x := x + roundi(dir.x)
		var next_z := z + roundi(dir.z)

		if grid_manager.is_free(next_x, next_z):
			directions_disponibles.append(dir)

	# Aucune direction disponible
	if directions_disponibles.is_empty():
		return

	# Choisir une direction libre au hasard
	direction = directions_disponibles.pick_random()
	
	if direction == Vector3.ZERO:
		# L'ennemi s'arrête
		temps_stop = randf_range(0.5, 1)
		velocity.x = 0
		velocity.z = 0
		return

	# Orienter l'ennemi dans cette direction
	if direction == Vector3.LEFT:
		rotation_degrees.y = 180
	elif direction == Vector3.RIGHT:
		rotation_degrees.y = 0
	elif direction == Vector3.FORWARD:
		rotation_degrees.y = 90
	elif direction == Vector3.BACK:
		rotation_degrees.y = -90

func ragdoll() -> void:
	vivant = false

	# Créer le corps physique
	rigid_body = RigidBody3D.new()
	get_parent().add_child(rigid_body)

	# Le mettre exactement à la place de l'ennemi
	rigid_body.global_transform = global_transform

	# Transférer les éléments au RigidBody
	$CollisionShape3D.reparent(rigid_body, true)
	$Corpse.reparent(rigid_body, true)

	# Direction aléatoire
	var projection := Vector3(
		randf_range(-1.0, 1.0),
		0.0,
		randf_range(-1.0, 1.0)
	).normalized()

	# Projection
	rigid_body.linear_velocity = (
		projection * KNOCKBACK_FORCE
		+ Vector3.UP * KNOCKBACK_UP
	)

	# Pirouette
	rigid_body.angular_velocity = Vector3(
		randf_range(-ROTATION_FORCE, ROTATION_FORCE),
		randf_range(-ROTATION_FORCE, ROTATION_FORCE),
		randf_range(-ROTATION_FORCE, ROTATION_FORCE)
	)
	# Supprimer le ragdoll après 10 secondes
	get_tree().create_timer(10.0).timeout.connect(rigid_body.queue_free)


	# Supprimer l'ancien CharacterBody
	queue_free()
	
func kill() -> void:
	enemy_dead.emit()
	$Corpse/CPUParticles3D.emitting = true
	$Corpse/AudioStreamPlayer3D.play()
	ragdoll()

func _on_area_3d_body_entered(body: Node3D) -> void:
	body_touched.emit(body)
