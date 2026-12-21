extends Area2D

@export var total_uses = 3
var used = 0
var equiped_spell = false
var using = false
var player
var use_text = "healed 3"
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$equipe.hide()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if using == true:
		player.health += 3
		used += 1
		using = false
		
	var move_right = Input.is_action_just_pressed("Move_right")
	var move_left = Input.is_action_just_pressed("Move_left")
	var move_up = Input.is_action_just_pressed("Move_up")
	var move_down = Input.is_action_just_pressed("Move_down")
	if player != null && player.equiped_spell == self:
		if move_right && $"/root/Global".in_combat == false:
			position.x += player.speed
		elif move_right && player.moved < player.move_speed && $"/root/Global".player_turn:
				position.x += player.speed
				player.moved += 1
		
		if move_left && $"/root/Global".in_combat == false:
			position.x -= player.speed
		elif move_left && player.moved < player.move_speed && $"/root/Global".player_turn:
				position.x -= player.speed
				player.moved += 1
		
		if move_down && $"/root/Global".in_combat == false:
			position.y += player.speed
		elif move_down && player.moved < player.move_speed && $"/root/Global".player_turn:
				position.y += player.speed
				player.moved += 1
		
		if move_up && $"/root/Global".in_combat == false:
			position.y -= player.speed
		elif move_up && player.moved < player.move_speed && $"/root/Global".player_turn:
				position.y -= player.speed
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
		player = area


func _on_area_exited(area: Area2D) -> void:
	if area.is_in_group("player"):
		$equipe.hide()


func _on_equipe_pressed() -> void:
	player.equiped_spell = self
	equiped_spell = true
	player.spell_name =  "cure wounds"
	$equipe.hide()
