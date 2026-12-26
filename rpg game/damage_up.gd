extends Area2D

@export var total_uses = 2
var used = 0
var buffed = false
var using = false
var time_left = 0
var time_down = false
var player
var equiped_spell = false
var was_taken = false
var use_text = "Damage increased"
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$equipe.hide()
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if using == true:
		player.attack_damage += 1
		used += 1
		time_left = 3
		using = false
		buffed = false
	
	player = get_tree().get_first_node_in_group("player")
	
	if player != null:
		if player.damage_spell_taken == true && was_taken == false:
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
		
		if $"/root/Global".player_turn == true && time_left != 0 && time_down == false:
			time_left -= 1
			time_down = true
		elif $"/root/Global".player_turn == false:
			time_down = false
		if time_left == 0 && buffed == true:
			player.attack_damage -= 1
			buffed = false
	if equiped_spell == true && player.equiped_spell != self:
		equiped_spell = false
		global_position = player.global_position


func _on_area_shape_entered(area_rid: RID, area: Area2D, area_shape_index: int, local_shape_index: int) -> void:
	if area.is_in_group("player"):
		$equipe.show()


func _on_area_exited(area: Area2D) -> void:
	if area.is_in_group("player"):
		$equipe.hide()


func _on_equipe_pressed() -> void:
	was_taken = true
	player.equiped_spell = self
	player.damage_spell_taken = true
	$equipe.hide()
	player.spell_name =  "minor damage spell"
	equiped_spell = true
