extends Camera3D

var node_to_follow : Node3D

var initial_x : float
var initial_z : float

func _ready() -> void: 
	initial_x = position.x
	initial_z = position.z

func setup(_node_to_follow : Node3D)-> void:
	node_to_follow = _node_to_follow

func _process(delta: float) -> void:
	position.x = node_to_follow.position.x + initial_x
	position.z = node_to_follow.position.z + initial_z
