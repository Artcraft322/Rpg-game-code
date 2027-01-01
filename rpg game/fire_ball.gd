extends Area2D

@export var total_uses = 2
@export var damage = 8
var used = 0
var using = false
var player
var equiped_spell = false
var was_taken = false
var use_text = "Fireball"
var enemies_in_blast_area = []
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$equipe.hide()
	$Blast_area.hide()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if using == true:
		if enemies_in_blast_area != []:
			$Blast_area/explosion.play()
			$Blast_area.global_position = enemies_in_blast_area.front().global_position
			$Blast_area.show()
			for enemy in enemies_in_blast_area:
				enemy.health -= damage
			
			using = false
			await  get_tree().create_timer(1).timeout
			$Blast_area.hide()
			used += 1
			print(used)
			$Blast_area.global_position = player.global_position
		else:
			$"/root/Global".assigned_text = "no one in the blast range"
			using = false
		
		

	
	player = get_tree().get_first_node_in_group("player")
	
	if player != null:
		if player.fireball_taken == true && was_taken == false:
			queue_free()
	
	var move_right = Input.is_action_just_pressed("Move_right")
	var move_left = Input.is_action_just_pressed("Move_left")
	var move_up = Input.is_action_just_pressed("Move_up")
	var move_down = Input.is_action_just_pressed("Move_down")
	if player != null && player.equiped_spell == self:
		if move_right && $"/root/Global".in_combat == false:
			global_position.x += player.speed
		elif move_right && player.moved < player.move_speed && $"/root/Global".player_turn:
				global_position.x += player.speed
				player.moved += 1
		
		if move_left && $"/root/Global".in_combat == false:
			global_position.x -= player.speed
		elif move_left && player.moved < player.move_speed && $"/root/Global".player_turn:
				global_position.x -= player.speed
				player.moved += 1
		
		if move_down && $"/root/Global".in_combat == false:
			global_position.y += player.speed
		elif move_down && player.moved < player.move_speed && $"/root/Global".player_turn:
				global_position.y += player.speed
				player.moved += 1
		
		if move_up && $"/root/Global".in_combat == false:
			global_position.y -= player.speed
		elif move_up && player.moved < player.move_speed && $"/root/Global".player_turn:
				global_position.y -= player.speed
				player.moved += 1
		
		if  $"/root/Global".player_turn == false:
			player.moved = 0
			player.move_speed = 6
		
	
	
	if equiped_spell == true && player.equiped_spell != self:
		equiped_spell = false
		global_position = player.global_position



func _on_area_shape_entered(_area_rid: RID, area: Area2D, _area_shape_index: int, _local_shape_index: int) -> void:
	if area.is_in_group("player"):
		$equipe.show()


func _on_area_exited(area: Area2D) -> void:
	if area.is_in_group("player"):
		$equipe.hide()


func _on_equipe_pressed() -> void:
	was_taken = true
	player.equiped_spell = self
	player.fireball_taken = true
	$equipe.hide()
	$Blast_area.global_position = player.global_position
	player.spell_name =  "Fireball"
	equiped_spell = true
	await  get_tree().create_timer(1).timeout
	$Blast_area.global_position = player.global_position


func _on_blast_area_area_entered(area: Area2D) -> void:
	if area.is_in_group("enemy"):
		enemies_in_blast_area.append(area)


func _on_blast_area_area_exited(area: Area2D) -> void:
	if area.is_in_group("enemy"):
		enemies_in_blast_area.erase(area)
