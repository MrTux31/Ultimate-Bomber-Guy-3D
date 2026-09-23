extends CharacterBody3D


const SPEED = 2.0
const JUMP_VELOCITY = 4.5

#Position sur la grille
var x_position : int
var y_position : int



func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		#velocity += get_gravity() * delta
		pass
	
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
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	move_and_slide()
