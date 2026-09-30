extends Node
@onready var hud = $"../../Hud"


func setup(player : Player) -> void :
	#Connecting signals
	player.lost_hp.connect(_on_player_lost_hp)
	player.bomb_capacity_changed.connect(_on_player_bomb_capacity_changed)
	player.bomb_range_changed.connect(_on_player_bomb_range_changed)
	#First initialization of the HUD
	_update_hud(player)
	
func _update_hud(player: Player) -> void:
	hud.set_health(player.health_points)
	hud.set_bomb_capacity(player.bomb_capacity)
	hud.set_bomb_range(player.bomb_range)
	
func _on_player_lost_hp(player : Player) -> void : 
	hud.set_health(player.health_points)
	
func _on_player_bomb_capacity_changed(player : Player) -> void : 
	hud.set_bomb_capacity(player.bomb_capacity)
	
func _on_player_bomb_range_changed(player : Player) -> void : 
	hud.set_bomb_range(player.bomb_range)
