extends Camera3D
const MIN_CAM_DISTANCE : float = 10
var offset_direction : Vector3 = Vector3(0,5,3)
var zoom_sensitivity : int = 1

var node_to_follow : Node3D
var nodes_to_follow : Array[Node3D] = []


func add_node_to_follow(node : Node3D) -> void :
	if not node in nodes_to_follow :
		nodes_to_follow.append(node)

func remove_node_to_follow(node : Node3D) -> void:
	nodes_to_follow.erase(node)

func _process(_delta: float) -> void:
	var average_pos : Vector3 = average_position()
	
	#Getting the max distance
	var max_distance : float =  0.0
	for node in nodes_to_follow :
		var distance = node.global_position.distance_to(average_pos)
		if distance > max_distance:
			max_distance = distance
	max_distance = max(max_distance, MIN_CAM_DISTANCE)
	var offset = offset_direction.normalized() * max_distance * zoom_sensitivity
	
	global_position = average_pos  + offset
	look_at(average_pos)
	
func average_position()-> Vector3:
	if nodes_to_follow.is_empty():
		return Vector3.ZERO
		
	var some_positions : Vector3 = Vector3.ZERO
	for node in nodes_to_follow:
		some_positions += node.global_position
	
	return some_positions/nodes_to_follow.size()
	
