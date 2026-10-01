extends Node

var players_hud : Dictionary[Player, Hud]

func setup(player : Player, hud : Hud) -> void :
	#Connecting signals
	player.lost_hp.connect(_on_player_lost_hp)
	player.bomb_capacity_changed.connect(_on_player_bomb_capacity_changed)
	player.bomb_range_changed.connect(_on_player_bomb_range_changed)
	
	#Saving the HUD for the player
	players_hud[player] = hud
	#First initialization of the HUD
	_update_hud(player)
	show_hud(player)

##Set the player's hud visible
func show_hud(player : Player) -> void :
	players_hud[player].visible = true	

##Hide the player's hud
func hide_hud(player : Player) -> void :
	players_hud[player].visible = false	
	
func _update_hud(player: Player) -> void:
	var hud : Hud = players_hud[player]
	hud.set_health(player.health_points)
	hud.set_bomb_capacity(player.bomb_capacity)
	hud.set_bomb_range(player.bomb_range)
	hud.set_name_text("Player "+str(player.player_id))
	
func _on_player_lost_hp(player : Player) -> void : 
	var hud : Hud = players_hud[player]
	hud.set_health(player.health_points)
	
func _on_player_bomb_capacity_changed(player : Player) -> void : 
	var hud : Hud = players_hud[player]
	hud.set_bomb_capacity(player.bomb_capacity)
	
func _on_player_bomb_range_changed(player : Player) -> void : 
	var hud : Hud = players_hud[player]
	hud.set_bomb_range(player.bomb_range)
