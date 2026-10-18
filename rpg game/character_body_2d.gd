extends Area2D
var initiative = 0 #will determine the turn order
@export var initiative_bonus = 1 #determines how much gets added to the d20 after its rolled for initiative
var initiated = false # if the turn order has been determined
@export var attack_bonus = 4 #determines how much gets added to the d20 after its rolled for when the player attacks
@export var attack_damage = 3  #determines how much damage the players attacks will do to the enemy if the attack hits
const speed = 95
@export var health = 10 
@export var armor = 12
var move_speed = 6
var moved = 0
var action = false
var is_enemy_in_attack = false
var enemy_in_attack = null
var tilemap = null
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	tilemap = get_tree().get_first_node_in_group("path")
	cell_center()


 
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	#mouvement variables
	var move_right = Input.is_action_just_pressed("Move_right") 
	var move_left = Input.is_action_just_pressed("Move_left")
	var move_up = Input.is_action_just_pressed("Move_up")
	var move_down = Input.is_action_just_pressed("Move_down")
	
	if health <= 0:
		pass
	
	
	# mouvement and limited mouvement in combat
	if move_right && $"/root/Global".in_combat == false:
		position.x += speed
	elif move_right && moved < move_speed && $"/root/Global".player_turn:
		position.x += speed
		moved += 1
	
	if move_left && $"/root/Global".in_combat == false:
		position.x -= speed
	elif move_left && moved < move_speed && $"/root/Global".player_turn:
		position.x -= speed
		moved += 1
	
	if move_down && $"/root/Global".in_combat == false:
		position.y += speed
	elif move_down && moved < move_speed && $"/root/Global".player_turn:
		position.y += speed
		moved += 1
	
	if move_up && $"/root/Global".in_combat == false:
		position.y -= speed
	elif move_up && moved < move_speed && $"/root/Global".player_turn:
		position.y -= speed
		moved += 1
	
	if  $"/root/Global".player_turn == false:
		moved = 0
		move_speed = 6
		action = false
	
	if $"/root/Global".in_combat && initiated == false: #rolls initiative
		initiative = randi_range(1,20) + initiative_bonus
		initiated = true
		$"/root/Global".player_init = initiative
	
	if $"/root/Global".in_combat && initiated && $"/root/Global".player_turn:
		on_turn()




func on_turn():
	var dash = Input.is_action_just_pressed("dash")
	var attack = Input.is_action_just_pressed("attack")
	var dodge = Input.is_action_just_pressed("dodge")
	var end = Input.is_action_just_pressed("end_turn")
	
	if action == false:
		
		if dash: #increase mouvement if dodging
			
			move_speed = 12
			action = true
			$"/root/Global".assigned_text = "mouvement speed now 12 for this turn"
		elif attack:
			if is_enemy_in_attack == true:
				attack()
				
			else:
				$"/root/Global".assigned_text = "no one in range"
			action = true
			
		elif dodge:
			armor = 15
			
			$"/root/Global".assigned_text = "armor increased for this turn"
	if end:
		$"/root/Global".player_turn = false
		$"/root/Global".enemy_turn = true
		action = false
		move_speed = 6
		moved = 0
		armor = 12
		$"/root/Global".assigned_text = "end of turn"
	
	

func attack():
	var attack_power = randi_range(1, 20) + attack_bonus
	
	
	if attack_power >= enemy_in_attack.armor:
		enemy_in_attack.health -= attack_damage
		print(enemy_in_attack.health)
		$"/root/Global".assigned_text = "hit for " + str(attack_power) + " " + str(enemy_in_attack.health) + "hp remaining"
	else:
		$"/root/Global".assigned_text = "miss for " + str(attack_power)
	
	

func _on_attack_area_shape_entered(area_rid: RID, area: Area2D, area_shape_index: int, local_shape_index: int) -> void:
	if area.is_in_group("enemy"):
		is_enemy_in_attack = true
		enemy_in_attack = area

func _on_attack_area_shape_exited(area_rid: RID, area: Area2D, area_shape_index: int, local_shape_index: int) -> void:
	if area.is_in_group("enemy"):
		is_enemy_in_attack = false

func cell_center():
	var currentpos: Vector2i = tilemap.local_to_map(global_position)
	var centeredpose: Vector2 = tilemap.to_global(currentpos)
	
	global_position = centeredpose
