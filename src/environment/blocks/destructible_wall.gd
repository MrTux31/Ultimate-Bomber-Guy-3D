class_name DestructibleWall
extends StaticBody3D

func destroy() -> void :
	queue_free()
