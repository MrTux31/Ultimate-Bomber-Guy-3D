extends Camera3D

var node_to_follow : Node3D



func setup(_node_to_follow : Node3D)-> void:
	node_to_follow = _node_to_follow

func _process(_delta: float) -> void:
	position.x = node_to_follow.global_position.x
	position.z = node_to_follow.global_position.z + 4
