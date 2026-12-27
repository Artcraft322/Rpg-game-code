extends Node2D
var move_speed = 6
var moved = 0
var camera_speed = 95
var current_text: String
var jim_talked = 0
var can_talk_to_jim = false
var farmer_talked = 0
var can_talk_to_farmer = false
var fight_music_playing = false
var village
var start_area
var cave

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	randomize() #makes sure that random functions work properly 

	$Camera2D/actions.hide()
	$Camera2D/pause_screen.hide()
	$Jim/Speak.hide()


func text_in_box():
	$Camera2D/textbox/Text.text = $"/root/Global".assigned_text
	

func _process(_delta: float) -> void:
	start_area = get_tree().get_first_node_in_group("start_area")
	village = get_tree().get_first_node_in_group("village")
	cave = get_tree().get_first_node_in_group("cave")
	var speak = Input.is_action_just_pressed("speak")
	var dash = Input.is_action_just_pressed("dash")
	var move_right = Input.is_action_just_pressed("Move_right")
	var move_left = Input.is_action_just_pressed("Move_left")
	var move_up = Input.is_action_just_pressed("Move_up")
	var move_down = Input.is_action_just_pressed("Move_down")
	var pause = Input.is_action_just_pressed("pause")
	if dash == true:
		move_speed = 12
	
	if current_text != $"/root/Global".assigned_text:
		text_in_box()
		current_text = $"/root/Global".assigned_text
	
	$Camera2D.position = $player.position

	
	if move_right && $"/root/Global".in_combat == false:
		$Camera2D.position.x += camera_speed
	elif move_right && moved < move_speed && $"/root/Global".player_turn:
			$Camera2D.position.x += camera_speed
			moved += 1
	
	if move_left && $"/root/Global".in_combat == false:
		$Camera2D.position.x -= camera_speed
	elif move_left && moved < move_speed && $"/root/Global".player_turn:
			$Camera2D.position.x -= camera_speed
			moved += 1
	
	if move_down && $"/root/Global".in_combat == false:
		$Camera2D.position.y += camera_speed
	elif move_down && moved < move_speed && $"/root/Global".player_turn:
			$Camera2D.position.y += camera_speed
			moved += 1
	
	if move_up && $"/root/Global".in_combat == false:
		$Camera2D.position.y -= camera_speed
	elif move_up && moved < move_speed && $"/root/Global".player_turn:
			$Camera2D.position.y -= camera_speed
			moved += 1
	
	if  $"/root/Global".player_turn == false:
		moved = 0
		move_speed = 6
	
	if $"/root/Global".in_combat:
		$Camera2D/actions.show()
	
	$Camera2D/health.text = "health: " + str($player.health)
	
	for enemie in $"/root/Global".enemies:
		if is_instance_valid(enemie):
			if enemie.health <= 0 && enemie.is_inside_tree():
				$"/root/Global".occupied_cells.erase(enemie.current_cell)
				enemie.global_position.x += 10000
				$"/root/Global".enemies.erase(enemie.enemy)
				enemie.queue_free()
				
	
	if $"/root/Global".reset:
		$player.global_position = $player.last_respawn
		for enemie in $"/root/Global".enemies:
			enemie.health = enemie.max_health
			enemie.global_position = enemie.spawn
			enemie.player_inrange = false
			enemie.triggered = false
			enemie.has_action = false
			enemie.initiative = 0
		$"/root/Global".occupied_cells = {}
		$"/root/Global".reset = false
		$"/root/Global".in_combat = false
		$"/root/Global".assigned_text = ""
		$"/root/Global".enemies = []
	
	if $"/root/Global".in_combat == false:
		$Camera2D/actions.hide()
	
	
	if pause:
		$Camera2D/pause_screen.show()
		get_tree().paused = true
	
	
	
	if can_talk_to_jim && $"/root/Global".in_combat == false:
		if speak && jim_talked == 0:
			$"/root/Global".assigned_text = "Hello there, my name is jim"
			jim_talked = 1
		elif speak && jim_talked == 1:
			$"/root/Global".assigned_text = "The village is right up this path"
			jim_talked = 2
		elif speak && jim_talked == 2:
			$"/root/Global".assigned_text = "Their is a cave towards your left"
	
	if can_talk_to_farmer && $"/root/Global".in_combat == false:
		#TODO replace his sprite
		if speak && farmer_talked == 0:
			$"/root/Global".assigned_text = "Hi, I'm a farmer"
			farmer_talked = 1
		elif speak && farmer_talked == 1:
			$"/root/Global".assigned_text = "I lost my chickens could you find them for me?"
			$player.chicken_quest = true
		elif $player.chicken_quest == true && $player.has_chickens == true or farmer_talked == 2:
			$"/root/Global".assigned_text = "Thank you!  (No reward yet)"
			$player.chicken_quest = false
			$player.has_chickens = false
			farmer_talked = 2
		
	
	if $"/root/Global".in_combat && fight_music_playing == false:
		$fightmusic.play()
		fight_music_playing = true
		
	elif $"/root/Global".in_combat == false:
		$fightmusic.stop()
		fight_music_playing = false


func _on_continue_pressed() -> void:
	$Camera2D/pause_screen.hide()
	get_tree().paused = false


func _on_quit_pressed() -> void:
	get_tree().quit()


func _on_jim_area_shape_entered(_area_rid: RID, area: Area2D, _area_shape_index: int, _local_shape_index: int) -> void:
	if area != null:
		if area.is_in_group("player"):
			$Jim/Speak.show()
			can_talk_to_jim = true


func _on_jim_area_shape_exited(_area_rid: RID, area: Area2D, _area_shape_index: int, _local_shape_index: int) -> void:
	if area != null:
		if area.is_in_group("player"):
			$Jim/Speak.hide()
			can_talk_to_jim = false


func _on_fightmusic_finished() -> void:
	$fightmusic.play()


func _on_village_door_area_shape_entered(_area_rid: RID, area: Area2D, _area_shape_index: int, _local_shape_index: int) -> void:
	if village == null:
		if area.is_in_group("player"):
			call_deferred("village_load")


func village_load():
	var village_load = load("res://village_map.tscn").instantiate()
	start_area.clear()
	start_area.queue_free()
	
	$"/root/Global".in_combat = false
	$"/root/Global".enemies = []
	get_tree().current_scene.add_child(village_load)
			
	village_load.global_position.x = $player.global_position.x - 148
	village_load.global_position.y = $player.global_position.y + 23
	$player.last_respawn = $player.global_position
	$"/root/Global".occupied_cells = {}


func _on_village_exit_area_shape_entered(_area_rid: RID, area: Area2D, _area_shape_index: int, _local_shape_index: int) -> void:
	if start_area == null:
		if area.is_in_group("player"):
			call_deferred("start_load")


func start_load() -> void:
	var start_area_load = load("res://startarea.tscn").instantiate()
	if village != null:
		village.clear()
		village.queue_free()
	if cave != null:
		cave.clear()
		cave.queue_free()
	$"/root/Global".in_combat = false
	get_tree().current_scene.add_child(start_area_load)
	start_area_load.global_position.x = -148
	start_area_load.global_position.y = 23
	$player.last_respawn = $player.global_position
	$"/root/Global".occupied_cells = {}

func _on_cave_entrance_area_shape_entered(_area_rid: RID, area: Area2D, _area_shape_index: int, _local_shape_index: int) -> void:
	if cave == null:
		if area.is_in_group("player"):
			call_deferred("cave_load")
	if start_area == null:
		if area.is_in_group("player"):
			call_deferred("start_load")


func cave_load():
	var cave_load = load("res://cave.tscn").instantiate()
	start_area.clear()
	start_area.queue_free()
	$"/root/Global".in_combat = false
	$"/root/Global".occupied_cells = {}
	get_tree().current_scene.add_child(cave_load)
	$player.last_respawn = $player.global_position
	cave_load.global_position.x = $player.global_position.x - 148
	cave_load.global_position.y = $player.global_position.y + 23

func _on_the_farmer_area_entered(area: Area2D) -> void:
	if area != null:
		if area.is_in_group("player"):
			$The_farmer/Speak.show()
			can_talk_to_farmer = true


func _on_the_farmer_area_exited(area: Area2D) -> void:
	if area != null:
		if area.is_in_group("player"):
			$The_farmer/Speak.hide()
			can_talk_to_farmer = false
