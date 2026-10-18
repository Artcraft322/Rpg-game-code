extends Area2D
var initiative = 0
@export var initiative_bonus = 1
@export var attack_bonus = 1
@export var attack_power = 3
@export var health = 13
@export var armor = 12
var tilemap = null
var player = null
var has_action = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if not is_inside_tree():
		await  tree_entered
	
	await get_tree().physics_frame
	
	tilemap = get_tree().get_first_node_in_group("path")
	player = get_tree().get_first_node_in_group("player")



# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	if $"/root/Global".in_combat == true: 
		await get_tree().process_frame
		if $"/root/Global".enemy_turn == true && has_action == false: #determines if its his turn
			has_action = true
			on_turn()
			
	
	if health <= 0:
		hide()
		global_position.x = 1111





func on_turn():
	$"/root/Global".assigned_text = " Goblin is thinking"
	await get_tree().create_timer(1).timeout
	
	var action = 1
	
	if health >= 5: #determines if he might dash or not 
			action = randi_range(1,2)
	else:
			pass#action = randi_range(1,3)
	
	if action == 1: #attack action
		var current_path = tilemap.get_path_to_player( global_position ,player.global_position) 
		var moved = 0
		
		if current_path.size() > 1:
			for size in range(1, current_path.size()):
				if moved < 6:
					var next_tile = current_path[size]
					var targetpos = tilemap.to_global(tilemap.map_to_local(next_tile))
					global_position = targetpos 
					print(global_position)
					await get_tree().create_timer(0.5).timeout #makes the goblin wait half a second before moving
					moved += 1
				else:
					pass
		attack()
		
		$"/root/Global".enemy_turn = false
		$"/root/Global".player_turn = true
		has_action = false
	
	elif action == 2: #dodge action
		armor = 15
		$"/root/Global".assigned_text = "goblin dodges increasing its armor"
		
		$"/root/Global".enemy_turn = false
		$"/root/Global".player_turn = true
		has_action = false
	
	#TODO add dash action
	
func cell_center():
	var currentpos: Vector2i = tilemap.local_to_map(global_position)
	var centeredpose: Vector2 = tilemap.to_global(currentpos)
	
	global_position = centeredpose

func attack():
	var attack_dice = randi_range(1,20) + attack_bonus
	if attack_dice >= player.armor:
		player.health -= attack_power
		$"/root/Global".assigned_text = " you got hit for " + str(attack_power) + " " + str(player.health) + "hp remaining"
	else:
		$"/root/Global".assigned_text = "goblin missed"

func _on_area_2d_area_shape_entered(area_rid: RID, area: Area2D, area_shape_index: int, local_shape_index: int) -> void:
	if area.is_in_group("player") && $"/root/Global".in_combat == false:
		$"/root/Global".in_combat = true
		initiative = randi_range(1,20) + initiative_bonus
		$"/root/Global".enemy_init = initiative
