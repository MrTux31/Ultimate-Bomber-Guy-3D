class_name GridManager
extends Node3D

@export var grid_width: int = 13
@export var grid_height: int = 11
@export var cell_size: float = 2.0

const WallScene := preload("res://src/environment/blocks/MursIndestructibles.tscn")

func _ready() -> void:
	generate_floor()
	generate_border()
	generate_pillars()

func generate_floor() -> void:
	var floor_body := StaticBody3D.new()
	add_child(floor_body)

	var collision := CollisionShape3D.new()
	var boundary_shape := WorldBoundaryShape3D.new()
	boundary_shape.plane = Plane(Vector3.UP, 0.0)
	collision.shape = boundary_shape
	floor_body.add_child(collision)

	var mesh_instance := MeshInstance3D.new()
	var plane_mesh := PlaneMesh.new()
	plane_mesh.size = Vector2(grid_width * cell_size, grid_height * cell_size)
	mesh_instance.mesh = plane_mesh
	mesh_instance.position = Vector3(
		(grid_width - 1) * cell_size / 2.0,
		0.0,
		(grid_height - 1) * cell_size / 2.0
	)
	floor_body.add_child(mesh_instance)

func generate_border() -> void:
	for x in range(grid_width):
		for z in range(grid_height):
			if x == 0 or x == grid_width - 1 or z == 0 or z == grid_height - 1:
				place_wall(x, z)

func generate_pillars() -> void:
	for x in range(1, grid_width - 1):
		for z in range(1, grid_height - 1):
			if x % 2 == 0 and z % 2 == 0:
				place_wall(x, z)

func place_wall(x: int, z: int) -> void:
	var wall := WallScene.instantiate()
	add_child(wall)
	wall.position = grid_to_world(x, z)

func grid_to_world(x: int, z: int) -> Vector3:
	return Vector3(x * cell_size, 0, z * cell_size)
