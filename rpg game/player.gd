extends Area2D
var initiative = 0 #will determine the turn order
@export var initiative_bonus = 1 #determines how much gets added to the d20 after its rolled for initiative
var initiated = false # if the turn order has been determined
@export var attack_bonus = 4 #determines how much gets added to the d20 after its rolled for when the player attacks
@export var attack_damage = 3  #determines how much damage the players attacks will do to the enemy if the attack hits
const speed = 95
@export var health = 10 
@export var max_health = 10
@export var armor = 12
var move_speed = 6
var moved = 0
var attacks = 0
var action = false
var enemies_in_attack_number = 0
var enemies_in_attack = []
var tilemap = null
var last_respawn: Vector2 
var equiped_spell: Node2D = null
var equiped_weapon: Node = null
var current_cell = null
var Base_armor = 12
var defeated_enemies = []
var xp = 0
var level = 0 
var immobilized = false
var rage_unlocked = false
var rage = false
var sneak_unlocked = false
var sneak_active = false
var flurry_unlocked = false
var inventory_open = false
var defeated_King = false
var spell_name: String
var weapon_name: String
var damage_spell_taken = false
var fireball_taken = false
var has_chickens = false
var chicken_quest = false
var GP = 0
var heal_potions = 0

#TODO make the defeated enemies system

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$levelupScreen.hide()
	tilemap = get_tree().get_first_node_in_group("path")
	cell_center()
	$Deathscreen.hide()
	last_respawn = global_position
	$inventory_menu.hide()
	
	for layer in get_tree().get_nodes_in_group("solid"):
		for cell in layer.get_used_cells():
			$"/root/Global".occupied_cells[cell] = true


 
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	cell_center()
	var move_right = Input.is_action_just_pressed("Move_right") 
	var move_left = Input.is_action_just_pressed("Move_left")
	var move_up = Input.is_action_just_pressed("Move_up")
	var move_down = Input.is_action_just_pressed("Move_down")
	var inventory = Input.is_action_just_pressed("open_inventory")
	
	if equiped_spell != null:
		equiped_spell.global_position = $spellslot.global_position
	if equiped_weapon != null:
		equiped_weapon.global_position = $weaponslot.global_position
		
	if inventory && inventory_open == false:
		$inventory_menu.show()
		$inventory_menu/inventory.hide()
		$inventory_menu/Quests.hide()
		inventory_open = true
		$inventory_menu/inventory/Equipement.text = "Equipement:"
		$inventory_menu/inventory/Abilities.text = "Abilities:"
		$inventory_menu/Quests/Quests.text = ""
		if equiped_weapon != null:
			$inventory_menu/inventory/Equipement.text += """
			""" + weapon_name
		if equiped_spell != null:
			$inventory_menu/inventory/Equipement.text += """
			""" + spell_name
		if rage_unlocked:
			$inventory_menu/inventory/Abilities.text += """
			""" + "rage"
		if sneak_unlocked:
			$inventory_menu/inventory/Abilities.text += """
			""" + "sneak attack"
		if flurry_unlocked:
			$inventory_menu/inventory/Abilities.text += """
			""" + "flurry of blows"
		
		if has_chickens:
			$inventory_menu/inventory/Equipement.text += """
			Some chickens!!!"""
		if chicken_quest == true:
			$inventory_menu/Quests/Quests.text = """
			Get the farmer's chickens"""
		if heal_potions > 0:
			$inventory_menu/inventory/Equipement.text += """
			Heal potions x""" + heal_potions
		if GP > 0:
			$inventory_menu/inventory/Equipement.text += """
			""" + str(GP) + " gold pieces"
		
		get_tree().paused = true
	
	elif get_tree().paused == true:
		if inventory && inventory_open == true:
			print("Close")
			get_tree().paused = false
			inventory_open = false
			$inventory_menu.hide()
	
	if immobilized == true:
		moved = move_speed
	
	
	if level == 0 && xp >= 20 && $"/root/Global".in_combat == false:
		max_health += 5
		health += 5
		level = 1
		$levelupScreen.show()
		$levelup_sound.play()
		get_tree().paused = true
	elif level == 1 && xp >= 55 && $"/root/Global".in_combat == false:
		max_health += 5
		health += 5
		level = 2
		$levelupScreen.show()
		$levelup_sound.play()
		if rage_unlocked:
			$levelupScreen/Label.text += """
			Damage increased by one"""
			$levelupScreen/Button.hide()
			$levelupScreen/Button3.hide()
			$levelupScreen/Label2.hide()
			$levelupScreen/Label3.hide()
			$levelupScreen/Label4.hide()
			$levelupScreen/Button2.text = "continue"
			attack_damage += 1
		elif sneak_unlocked:
			$levelupScreen/Label.text += """
			Hit bonus increased by 2"""
			$levelupScreen/Button.hide()
			$levelupScreen/Button3.hide()
			$levelupScreen/Label2.hide()
			$levelupScreen/Label3.hide()
			$levelupScreen/Label4.hide()
			$levelupScreen/Button2.text = "continue"
			attack_bonus += 2
		elif flurry_unlocked:
			$levelupScreen/Label.text += """
			 Armor increased by two"""
			$levelupScreen/Button.hide()
			$levelupScreen/Button3.hide()
			$levelupScreen/Label2.hide()
			$levelupScreen/Label3.hide()
			$levelupScreen/Label4.hide()
			$levelupScreen/Button2.text = "continue"
			Base_armor += 2

		get_tree().paused = true
	

	
	
	if tilemap == null:
		tilemap = get_tree().get_first_node_in_group("path")
	
	# mouvement and limited mouvement in combat
	if move_right && $"/root/Global".in_combat == false:
		$"/root/Global".occupied_cells.erase(current_cell)
		position.x += speed
		current_cell = tilemap.local_to_map(tilemap.to_local(global_position))
		if $"/root/Global".occupied_cells.has(current_cell):
			position.x -= speed
			current_cell = tilemap.local_to_map(tilemap.to_local(global_position))
		$"/root/Global".occupied_cells[current_cell] = true
	elif move_right && moved < move_speed && $"/root/Global".player_turn:
		$"/root/Global".occupied_cells.erase(current_cell)
		position.x += speed
		moved += 1
		current_cell = tilemap.local_to_map(tilemap.to_local(global_position))
		if $"/root/Global".occupied_cells.has(current_cell):
			position.x -= speed
			moved -= 1
			current_cell = tilemap.local_to_map(tilemap.to_local(global_position))
		$"/root/Global".occupied_cells[current_cell] = true
	
	if move_left && $"/root/Global".in_combat == false:
		$"/root/Global".occupied_cells.erase(current_cell)
		position.x -= speed
		current_cell = tilemap.local_to_map(tilemap.to_local(global_position))
		if $"/root/Global".occupied_cells.has(current_cell):
			position.x += speed
			current_cell = tilemap.local_to_map(tilemap.to_local(global_position))
		$"/root/Global".occupied_cells[current_cell] = true
	elif move_left && moved < move_speed && $"/root/Global".player_turn:
		$"/root/Global".occupied_cells.erase(current_cell)
		position.x -= speed
		moved += 1
		current_cell = tilemap.local_to_map(tilemap.to_local(global_position))
		if $"/root/Global".occupied_cells.has(current_cell):
			position.x += speed
			moved -= 1
			current_cell = tilemap.local_to_map(tilemap.to_local(global_position))
		$"/root/Global".occupied_cells[current_cell] = true
	
	if move_down && $"/root/Global".in_combat == false:
		$"/root/Global".occupied_cells.erase(current_cell)
		position.y += speed
		current_cell = tilemap.local_to_map(tilemap.to_local(global_position))
		if $"/root/Global".occupied_cells.has(current_cell):
			position.y -= speed
			current_cell = tilemap.local_to_map(tilemap.to_local(global_position))
		$"/root/Global".occupied_cells[current_cell] = true
	elif move_down && moved < move_speed && $"/root/Global".player_turn:
		$"/root/Global".occupied_cells.erase(current_cell)
		position.y += speed
		moved += 1
		current_cell = tilemap.local_to_map(tilemap.to_local(global_position))
		if $"/root/Global".occupied_cells.has(current_cell):
			position.y -= speed
			moved -= 1
			current_cell = tilemap.local_to_map(tilemap.to_local(global_position))
		$"/root/Global".occupied_cells[current_cell] = true
	
	if move_up && $"/root/Global".in_combat == false:
		$"/root/Global".occupied_cells.erase(current_cell)
		position.y -= speed
		current_cell = tilemap.local_to_map(tilemap.to_local(global_position))
		if $"/root/Global".occupied_cells.has(current_cell):
			position.y += speed
			current_cell = tilemap.local_to_map(tilemap.to_local(global_position))
		$"/root/Global".occupied_cells[current_cell] = true
	elif move_up && moved < move_speed && $"/root/Global".player_turn:
		$"/root/Global".occupied_cells.erase(current_cell)
		position.y -= speed
		moved += 1
		current_cell = tilemap.local_to_map(tilemap.to_local(global_position))
		if $"/root/Global".occupied_cells.has(current_cell):
			position.y += speed
			moved += 1
			current_cell = tilemap.local_to_map(tilemap.to_local(global_position))
		$"/root/Global".occupied_cells[current_cell] = true
	
	if  $"/root/Global".player_turn == false:
		moved = 0
		move_speed = 6
		action = false
	
	if $"/root/Global".in_combat && initiated == false: #rolls initiative
		initiative = randi_range(1,20) + initiative_bonus
		initiated = true
		$"/root/Global".player_init = initiative
		if sneak_unlocked == true:
			sneak_active = true
	
	
	if $"/root/Global".in_combat && initiated && $"/root/Global".player_turn:
		on_turn()
	
	if $"/root/Global".in_combat == false:
		initiated = false
		initiative = 0
	if health <= 0:
		$Deathscreen.show()
		get_tree().paused = true
	
	




func on_turn():
	var dash = Input.is_action_just_pressed("dash")
	var attack = Input.is_action_just_pressed("attack")
	var dodge = Input.is_action_just_pressed("dodge")
	var use_spell = Input.is_action_just_pressed("spell")
	var end = Input.is_action_just_pressed("end_turn")
	var heal = Input.is_action_just_pressed("heal")
	
	if action == false:
		
		if heal && heal_potions > 0:
			health += 3
			heal_potions -= 1
			if health > max_health:
				health = max_health
			
		
		if use_spell && equiped_spell != null:
			if equiped_spell.total_uses > equiped_spell.used:
				equiped_spell.using = true
				action = true
				$"/root/Global".assigned_text = equiped_spell.use_text
			else:
				$"/root/Global".assigned_text = "no uses left"
		elif use_spell:
			$"/root/Global".assigned_text = "no spell"
		
		if dash: #increase mouvement if dodging
			
			move_speed = 12
			action = true
			$"/root/Global".assigned_text = "mouvement speed now 12 for this turn"
		elif attack:
			if enemies_in_attack_number != 0:
				if attacks == 0:
					attackfunc()
					if flurry_unlocked == false:
						action = true
				elif flurry_unlocked && attacks == 1:
					attackfunc()
					if level == 1:
						action = true
				elif flurry_unlocked && attacks == 2:
					attackfunc()
					if level == 2:
						action = true
			else:
				$"/root/Global".assigned_text = "no one in range"
		elif dodge:
			armor += 5 
			
			$"/root/Global".assigned_text = "armor increased for this turn"
	if end:
		
		$"/root/Global".player_turn = false
		$"/root/Global".enemy_turn = true
		action = false
		attacks = 0
		move_speed = 6
		moved = 0
		armor = Base_armor
		$"/root/Global".assigned_text = "end of turn"
	
	

func attackfunc():
	var attack_power = randi_range(1, 20) + attack_bonus
	attacks += 1
	
	
	if attack_power >= enemies_in_attack.front().armor:
		if attack_power-attack_bonus == 20:
			attack_damage *= 2
			if sneak_active:
				attack_damage *= 2
				enemies_in_attack.front().health -= attack_damage
				attack_damage /= 2
				sneak_active = false
				$"/root/Global".assigned_text = "Critical hit!!!" + """ 
				sneak attack!!! """
			else:
				enemies_in_attack.front().health -= attack_damage
				$"/root/Global".assigned_text = "Critical hit!!!"
			attack_damage /= 2
			
		else:
			if sneak_active:
				attack_damage *= 2
				enemies_in_attack.front().health -= attack_damage
				attack_damage /= 2
				sneak_active = false
				$"/root/Global".assigned_text = "hit for " + str(attack_power) + """ 
				sneak attack!!! """
			else:
				enemies_in_attack.front().health -= attack_damage
				$"/root/Global".assigned_text = "hit for " + str(attack_power)
				
	else:
		if sneak_unlocked && sneak_active:
			sneak_active = false
		$"/root/Global".assigned_text = "missed for " + str(attack_power)
	
	

func _on_attack_area_shape_entered(_area_rid: RID, area: Area2D, _area_shape_index: int, _local_shape_index: int) -> void:
	if area.is_in_group("enemy"):
		enemies_in_attack_number += 1
		enemies_in_attack.append(area)

func _on_attack_area_shape_exited(_area_rid: RID, area: Area2D, _area_shape_index: int, _local_shape_index: int) -> void:
	if area != null:
		if area.is_in_group("enemy"):
			enemies_in_attack_number -= 1
			enemies_in_attack.erase(area)

func cell_center():
	if tilemap!= null:
		var local_pos: Vector2 = tilemap.to_local(global_position)
		var map_pos: Vector2i = tilemap.local_to_map(local_pos)
		var centered_local_pos: Vector2 = tilemap.map_to_local(map_pos)
		var centeredpose: Vector2 = tilemap.to_global(centered_local_pos)
		
		global_position = centeredpose
	for layer in get_tree().get_nodes_in_group("solid"):
		for cell in layer.get_used_cells():
			$"/root/Global".occupied_cells[cell] = true


func _on_retry_pressed() -> void:
	get_tree().paused = false
	$Deathscreen.hide()
	health = max_health
	$"/root/Global".reset = true
	
	for layer in get_tree().get_nodes_in_group("solid"):
		for cell in layer.get_used_cells():
			$"/root/Global".occupied_cells[cell] = true


func _on_button_pressed() -> void:
	if level == 1:
		rage_unlocked = true
		get_tree().paused = false
		$levelupScreen.hide()


func _on_button_2_pressed() -> void:
	if level == 1:
		sneak_unlocked = true
		get_tree().paused = false
		$levelupScreen.hide()
	elif level == 2:
		get_tree().paused = false
		$levelupScreen.hide()


func _on_inventory_pressed() -> void:
	$inventory_menu/inventory.show()
	$inventory_menu/Quests.hide()


func _on_button_3_pressed() -> void:
	if level == 1:
		flurry_unlocked = true
		attack_damage -= 1
		get_tree().paused = false
		$levelupScreen.hide()


func _on_continue_pressed() -> void:
	get_tree().paused = false
	$inventory_menu.hide()
	inventory_open = false


func _on_quests_pressed() -> void:
	$inventory_menu/inventory.hide()
	$inventory_menu/Quests.show()
