class_name Player
extends CharacterBody3D

#Signal emitted upon the player's death
signal dead(player : Player)
#Signal emitted when the player loses a health point
signal lost_hp(player : Player)
#Signal emitted when the player wants to put a bomb
signal bomb_requested(player : Player)
signal bomb_capacity_changed(player : Player)
signal bomb_range_changed(player : Player)
signal request_kick(player : Player)

const DEFAULT_HEALTH_POINTS = 3
const SPEED = 5

@export var player_id : int = 1
@export var health_points : int = DEFAULT_HEALTH_POINTS
@export var facing_direction : Vector2 
@export var is_invincible : bool = false
@export var player_color : Color = Color.RED
var player_material: Material

var respawn_animation : Tween 
#Maximum amount of bombs that the player is allowed to put (can increase with bonuses)
@export var bomb_capacity : int = 1
#The range of the player's bombs (can increase with bonuses)
@export var bomb_range : int = 1
#Timer used for the invincibility during respawn
@onready var invincible_timer : Timer = $InvincibleTimer
@onready var mesh : MeshInstance3D = $Corpse
@onready var damage_sound : AudioStreamPlayer3D = $DamageSound

#The element in the kick area of the player
var kick_target : Node3D


func _ready() -> void:
	player_material = StandardMaterial3D.new()
	player_material.albedo_color = player_color
	
	_apply_material(self)

## Spawns the player at a given position and facing a specific rotation in degrees.
## Uses current rotation by default.
func spawn(from_position : Vector3, from_facing_direction : Vector2) -> void:
	_hide_player(false)
	set_position(from_position)
	set_facing_direction(from_facing_direction)

## Respawn the player with a protection during a certain amount of time
func respawn(from_position : Vector3, from_facing_direction : Vector2) -> void:
	spawn(from_position, from_facing_direction)
	is_invincible = true
	invincible_timer.start()
	_animate_respawn()
	
func add_bomb_capacity(capacity_to_add : int = 1) -> void:
	bomb_capacity += capacity_to_add
	emit_signal("bomb_capacity_changed", self)

func add_bomb_range(capacity_to_add : int = 1) -> void:
	bomb_range += capacity_to_add
	emit_signal("bomb_range_changed", self)
	
func _on_invincible_timer_timeout() -> void:
	is_invincible = false
	#Stop animation
	if respawn_animation:
		respawn_animation.kill()
	#Reset to the default color
	player_material.albedo_color = player_color
		
## Deals damage to the player if they are alive. Emits 'lost_hp' and 'dead' signals if necessary.
func take_damage(amount : int) -> void:
	if !is_alive() or is_invincible:
		return
	damage_sound.play()
	_hide_player(true)
	health_points -= amount
	emit_signal("lost_hp",self)
	#Player dies
	if health_points <= 0:
		emit_signal("dead",self)

## Sets the player's health to zero and removes them from the scene.
func kill() -> void:
	queue_free()

## Returns true if the player's health is greater than zero.	
func is_alive() -> bool : 
	return health_points > 0
	
## Wait for input events
func _input(event: InputEvent) -> void:
	#Requesting a bomb
	if event.is_action_pressed("request_bomb_%s"%[player_id]):
		emit_signal("bomb_requested", self)
	if event.is_action_pressed("player_kick_bomb_%s"%[player_id]):
		emit_signal("request_kick", self)


func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
		
	var input_dir : Vector2
	if(Input.is_action_pressed("move_left_%s"%[player_id])):
		input_dir = Vector2.LEFT

	elif(Input.is_action_pressed("move_right_%s"%[player_id])):
		input_dir = Vector2.RIGHT

	elif(Input.is_action_pressed("move_up_%s"%[player_id])):
		input_dir = Vector2.UP

	elif(Input.is_action_pressed("move_down_%s"%[player_id])):
		input_dir = Vector2.DOWN
	
	var direction :=  Vector3(input_dir.x, 0, input_dir.y).normalized()
	if direction:
		#Rotate the body thanks to the direction that the player is facing
		set_facing_direction(input_dir)
		
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
	
	move_and_slide()
	
## Calculates the player's rotation angle around the Y-axis based on the direction they are facing.	
func set_facing_direction(direction: Vector2) -> void:
	if direction == Vector2.ZERO:
		return
	facing_direction = direction
	var direction_3d := Vector3(direction.x,0,direction.y)
	look_at(global_position + direction_3d,Vector3.UP)
	
func _hide_player(value : bool) -> void :
	if value:
		hide()
		#Disable collision
		$CollisionShape3D.set_deferred("disabled", true)
		#Prevents falling
		set_physics_process(false)
	else:
		show()
		$CollisionShape3D.set_deferred("disabled", false)
		set_physics_process(true)


### Makes the player color blink to signify that he is invincible
func _animate_respawn() -> void:
	respawn_animation = create_tween()
	respawn_animation.set_loops()
	respawn_animation.tween_property(
		player_material,
		"albedo_color",
		Color("#7da7ff"),
		0.15
	)
	respawn_animation.tween_property(
		player_material,
		"albedo_color",
		player_color,
		0.15
	)
	
func _apply_material(node: Node) -> void:
	if node is MeshInstance3D and node.is_in_group("skin"):
		node.mesh = node.mesh.duplicate()

		for i in range(node.mesh.get_surface_count()):
			node.mesh.surface_set_material(i, player_material)

	for child in node.get_children():
		_apply_material(child)

### Called when a body enters in the players's kick area3D	
func _on_range_kick_body_entered(body: Node3D) -> void:
	kick_target = body

### Called when a body leaves the player's kick area3D
func _on_range_kick_body_exited(body: Node3D) -> void:
	if body == kick_target:
		kick_target = null
