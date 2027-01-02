extends Area2D

var tilemap = null
var player = null
var initiative = 0
var player_inrange = false
@export var initiative_bonus = 3
@export var attack_bonus = 3
@export var attack_power = 3
@export var health = 16
@export var max_health = 16
@export var armor = 14
@export var xp_value = 10
@export var GP_value = 5
var has_action = false
var current_cell = null
var triggered = false
var enemy = self
var spawn
var minion = false
var gave_xp = false
var spit_range = false
var previous_cell = null



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	randomize()
	if not is_inside_tree():
		await  tree_entered
	
	await get_tree().physics_frame
	
	tilemap = get_tree().get_first_node_in_group("path")
	player = get_tree().get_first_node_in_group("player")
	spawn = global_position
	cell_center()


func cell_center():
	var local_pos: Vector2 = tilemap.to_local(global_position)
	var map_pos: Vector2i = tilemap.local_to_map(local_pos)
	var centered_local_pos: Vector2 = tilemap.map_to_local(map_pos)
	var centeredpose: Vector2 = tilemap.to_global(centered_local_pos)
	
	global_position = centeredpose

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	
	if $"/root/Global".reset == true && minion == true:
		queue_free()
	
	tilemap = get_tree().get_first_node_in_group("path")
	if tilemap != null:
		if $"/root/Global".in_combat && triggered: 
			await get_tree().process_frame
			if $"/root/Global".enemy_turn == true && has_action == false: #determines if its his turn
				has_action = true
				
	
	player = get_tree().get_first_node_in_group("player")
	$hp_display.text = str(health) + "hp"
	
	if health <= 0 && gave_xp == false:
		player.xp += xp_value
		gave_xp = true
		player.GP += GP_value

func on_turn():
	$"/root/Global".assigned_text = " Giant spider is thinking"
	await get_tree().create_timer(1).timeout
	armor = 12
	
	if player.immobilized == true:
		player.immobilized = false
	
	var action = randi_range(1,3)
	
	if action == 1: #attack action
		var current_path = tilemap.get_path_to_player( global_position ,player.global_position)
		current_cell = tilemap.local_to_map(tilemap.to_local(global_position))
		var moved = 0
		
		if current_path.size() > 1:
			$"/root/Global".occupied_cells.erase(current_cell)
			for size in range(1, current_path.size()):
				if moved < 6:
					var next_tile = current_path[size]
					if $"/root/Global".occupied_cells.has(next_tile) == false:
						previous_cell = tilemap.local_to_map(tilemap.to_local(global_position))
						var targetpos = tilemap.to_global(tilemap.map_to_local(next_tile))
						global_position = targetpos  
						await get_tree().create_timer(0.5).timeout #makes the goblin wait half a second before moving
						moved += 1
						current_cell = tilemap.local_to_map(tilemap.to_local(global_position))
						
				else:
					pass
		$"/root/Global".occupied_cells[previous_cell] = true
		attack()
		global_position = tilemap.to_global(tilemap.map_to_local(previous_cell))
		$"/root/Global".enemies_done += 1
		has_action = false
	
	elif action == 2:
		var current_path = tilemap.get_path_to_player( global_position ,player.global_position) 
		current_cell = tilemap.local_to_map(tilemap.to_local(global_position))
		var moved = 0
		
		if !spit_range:
			if current_path.size() > 1:
				$"/root/Global".occupied_cells.erase(current_cell)
				for size in range(1, current_path.size()):
					if moved < 6:
						var next_tile = current_path[size]
						if $"/root/Global".occupied_cells.has(next_tile) == false:
							var targetpos = tilemap.to_global(tilemap.map_to_local(next_tile))
							global_position = targetpos  
							await get_tree().create_timer(0.5).timeout #makes the goblin wait half a second before moving
							moved += 1
							current_cell = tilemap.local_to_map(tilemap.to_local(global_position))
	
		$"/root/Global".occupied_cells[current_cell] = true
		spit()
		$"/root/Global".enemies_done += 1
		has_action = false
	
	
	elif action == 3: #dodge action
		armor = 18
		$"/root/Global".assigned_text = "Giant spider dodges increasing its armor"
		
		$"/root/Global".enemies_done += 1
		has_action = false
	

func attack():
	if player_inrange:
		var attack_dice = randi_range(1,20) + attack_bonus
		if attack_dice >= player.armor:
			if player.rage_unlocked:
				if player.rage:
					player.health -= attack_power / 2
					$"/root/Global".assigned_text = """ you got bitten by the giant spider
					damage reduced by rage"""
					player.rage = false
				else:
					player.health -= attack_power
					$"/root/Global".assigned_text = """ you got bitten by the giant spider
					rage activated"""
					player.rage = true
			else:
				player.health -= attack_power
				$"/root/Global".assigned_text = "you got bitten by the giant spider"
		else:
			$"/root/Global".assigned_text = "Giant spider missed"
	else:
		$"/root/Global".assigned_text = "You are out of the giant spider's range"

func spit():
	if spit_range:
		var attack_dice = randi_range(1,20) + attack_bonus
		if attack_dice >= player.armor:
			if player.rage_unlocked:
				if player.rage:
					player.health -= attack_power / 2
					$"/root/Global".assigned_text = """ you got entangled by the web
					immobilized for 1 turn
					damage reduced by rage"""
					player.rage = false
					player.immobilized = true
				else:
					player.health -= attack_power
					$"/root/Global".assigned_text = """ you got entangled by the web
					immobilized for 1 turn
					rage activated"""
					player.rage = true
					player.immobilized = true
			else:
				player.health -= attack_power
				$"/root/Global".assigned_text = """ you got entangled by the web
				immobilized for 1 turn """
				player.immobilized = true
		else:
			$"/root/Global".assigned_text = "Giant spider missed"
	else:
		$"/root/Global".assigned_text = "You are out of the giant spider's range"




func _on_area_2d_area_entered(area: Area2D) -> void:
	if area.is_in_group("player"):
		if triggered == false:
			$"/root/Global".in_combat = true
			triggered = true
			initiative = randi_range(1,20) + initiative_bonus
			$"/root/Global".enemy_init = initiative
			$"/root/Global".enemies.append(enemy)
		spit_range = true


func _on_attack_range_area_entered(area: Area2D) -> void:
	if area.is_in_group("player"):
		player_inrange = true


func _on_attack_range_area_exited(area: Area2D) -> void:
	if area != null:
		if area.is_in_group("player"):
			player_inrange = false

func _on_area_2d_area_exited(area: Area2D) -> void:
	if area.is_in_group("player"):
		spit_range = false
