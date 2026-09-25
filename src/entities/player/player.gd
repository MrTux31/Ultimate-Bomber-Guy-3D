class_name Player
extends CharacterBody3D

#Signal emitted upon the player's death
signal dead
#Signal emitted when the player loses a health point
signal lost_hp
#Signal emitted when the player wants to put a bomb
signal bomb_requested(player : Player)

const DEFAULT_HEALTH_POINTS = 3
const SPEED = 10

var health_points : int = DEFAULT_HEALTH_POINTS
var facing_direction : Vector2

## Spawns the player at a given position and facing a specific rotation in degrees.
## Uses current rotation by default.
func spawn(position : Vector3, rotation_degrees: Vector3 = self.rotation_degrees) -> void: 
	set_position(position)
	self.rotation_degrees = rotation_degrees

## Resets the player's health points. Uses the default health value if none is provided.
func reset_health(new_health : int = DEFAULT_HEALTH_POINTS) -> void:
	health_points = new_health

## Deals damage to the player if they are alive. Emits 'lost_hp' and 'dead' signals if necessary.
func take_damage(amount : int) -> void:
	if !is_alive():
		return
	health_points -= amount
	emit_signal("lost_hp")
	
	#Player dies
	if health_points <= 0:
		emit_signal("dead")

## Sets the player's health to zero and removes them from the scene.
func kill() -> void:
	health_points = 0
	queue_free()

## Returns true if the player's health is greater than zero.	
func is_alive() -> bool : 
	return health_points > 0
	
## Wait for input events
func _input(event: InputEvent) -> void:
	#Requesting a bomb
	if event.is_action_pressed("request_bomb"):
		emit_signal("bomb_requested", self)

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
		
	var input_dir : Vector2
	if(Input.is_action_pressed("move_left")):
		input_dir = Vector2.LEFT
		rotation_degrees = Vector3(0,180,0)

	elif(Input.is_action_pressed("move_right")):
		input_dir = Vector2.RIGHT
		rotation_degrees = Vector3(0,0,0)

	elif(Input.is_action_pressed("move_up")):
		input_dir = Vector2.UP
		rotation_degrees = Vector3(0,90,0)

	elif(Input.is_action_pressed("move_down")):
		input_dir = Vector2.DOWN
		rotation_degrees = Vector3(0,-90,0)
	
	var direction :=  Vector3(input_dir.x, 0, input_dir.y).normalized()
	if direction:
		#Saving the direction that the player faces
		facing_direction = input_dir
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
		
	
	move_and_slide()
	

	

	
