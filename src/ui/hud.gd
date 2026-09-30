extends CanvasLayer
static var texture_hp = load("res://assets/textures/heart.png")

@onready var heart_container = $MarginContainer/VBoxContainer/HBoxContainer/HeartContainer
@onready var bomb_capacity = $MarginContainer/VBoxContainer/BombCapacity
@onready var bomb_range_label = $MarginContainer/VBoxContainer/BombRange


func set_health(amount: int)-> void:
	if not is_node_ready(): #TO DO : Trouver solution alternative
		await ready

	#Remove previous heart from the container
	for child in heart_container.get_children():
		child.queue_free()
	#Create each heart with the given amount
	for i in range(amount):
		var texture_rect = TextureRect.new()
		texture_rect.texture = texture_hp
		heart_container.add_child(texture_rect)
		texture_rect.expand_mode = TextureRect.STRETCH_KEEP
		
		
func set_bomb_capacity(capacity : int) -> void:
	await ready
	bomb_capacity.text = "Bomb Capacity :" + " " + str(capacity)
	
func set_bomb_range(bomb_range : int) -> void:
	await ready
	bomb_range_label.text = "Bomb Range :" + " " + str(bomb_range)
