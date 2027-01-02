extends Area2D
var initiative = 0
var player_inrange = false
@export var initiative_bonus = 1
@export var attack_bonus = 3
@export var attack_power = 3
@export var health = 35
@export var max_health = 35
@export var armor = 15
var tilemap = null
var player = null
var has_action = false
var current_cell = null
var triggered = false
var xp_value = 50
var enemy = self
var gave_xp = false
var spawn
#TODO finish occupied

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



# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	
	tilemap = get_tree().get_first_node_in_group("path")
	if tilemap != null:
		current_cell = tilemap.local_to_map(tilemap.to_local(global_position))
		if $"/root/Global".in_combat && triggered: 
			await get_tree().process_frame
			if $"/root/Global".enemy_turn == true && has_action == false: #determines if its his turn
				has_action = true
				
	
	$hp_display.text = str(health) + "hp"
	if player != null:
		if player.defeated_King == true:
			gave_xp = true
			health = 0 
		
	if health <= 0 && gave_xp == false:
		$"/root/Global".assigned_text = """The goblin king has been defeated
		 and you got some chickens!!!"""
		player.xp += xp_value
		gave_xp = true
		player.has_chickens = true
		player.defeated_King = true
		player.GP += 100
	

func on_turn():
	$"/root/Global".assigned_text = " The goblin king is thinking"
	await get_tree().create_timer(1).timeout
	
	var action = randi_range(1,4)
	armor = 15
	
	if action == 1 or action == 2: #attack action
		var current_path = tilemap.get_path_to_player( global_position ,player.global_position) 
		var moved = 0
		
		
		
		if current_path.size() > 1:
			$"/root/Global".occupied_cells.erase(current_cell)
			for size in range(1, current_path.size()):
				if !player_inrange:
					if moved < 6:
						var next_tile = current_path[size]
						if $"/root/Global".occupied_cells.has(next_tile):
							global_position.x -= 95
							moved += 1
						else:
							var targetpos = tilemap.to_global(tilemap.map_to_local(next_tile))
							global_position = targetpos 
							await get_tree().create_timer(0.5).timeout #makes the goblin wait half a second before moving
							moved += 1
							current_cell = tilemap.local_to_map(tilemap.to_local(global_position))
					else:
						pass
				else:
					pass
		$"/root/Global".occupied_cells[current_cell] = true
		$"/root/Global".assigned_text = "The goblin king attacks twice"
		attack()
		
		$"/root/Global".enemies_done += 1
		has_action = false
	
	elif action == 3: #dodge action
		armor = 17
		$"/root/Global".assigned_text = "The goblin king dodges increasing its armor"
		
		$"/root/Global".enemy_turn = false
		$"/root/Global".enemies_done += 1
		has_action = false
	
	elif action == 4:  
		$"/root/Global".assigned_text = "The goblin king summons minions!"
		$"/root/Global".enemies_done += 1
		has_action = false
		summon_goblin(randi_range(-5,5),randi_range(-5,5))

func cell_center():
	var local_pos: Vector2 = tilemap.to_local(global_position)
	var map_pos: Vector2i = tilemap.local_to_map(local_pos)
	var centered_local_pos: Vector2 = tilemap.map_to_local(map_pos)
	var centeredpose: Vector2 = tilemap.to_global(centered_local_pos)
	
	global_position = centeredpose

func attack():
	if player_inrange:
		var attack_dice = randi_range(1,20) + attack_bonus
		if attack_dice >= player.armor:
			player.health -= attack_power
			$"/root/Global".assigned_text = " you got hit by the goblin king's bow" 
		else:
			$"/root/Global".assigned_text = "The goblin king missed"
	else:
		$"/root/Global".assigned_text = "You are out of the goblin king's range"
	


func summon_goblin(posx, posy):
	var load_goblin = load("res://goblin.tscn").instantiate() 
	
	get_tree().current_scene.add_child(load_goblin)
	
	load_goblin.global_position.x =  global_position.x + posx * 95
	load_goblin.global_position.y = global_position.y + posy * 95
	
	load_goblin.health = 5
	load_goblin.minion = true
	load_goblin.xp_value = 0


func _on_area_2d_area_entered(area: Area2D) -> void:
	if area.is_in_group("player") && triggered == false:
		$"/root/Global".in_combat = true
		triggered = true
		initiative = randi_range(1,20) + initiative_bonus
		$"/root/Global".enemy_init = initiative
		$"/root/Global".enemies.append(enemy)


func _on_attackrange_area_entered(area: Area2D) -> void:
	if area.is_in_group("player"):
		player_inrange = true

func _on_attackrange_area_exited(area: Area2D) -> void:
	if area != null:
		if area.is_in_group("player"):
			player_inrange = false
