class_name DestructibleWall
extends StaticBody3D

signal destroyed(wall : DestructibleWall)

func destroy() -> void :
	emit_signal("destroyed", self) 
	queue_free()
