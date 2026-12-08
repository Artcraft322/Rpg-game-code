extends Node2D
var move_speed = 6
var moved = 0
var camera_speed = 95
var current_text: String

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	randomize() #makes sure that random functions work properly 
	load_goblin(0,-400)
	$Camera2D/actions.hide()

@export var word_delay = 0.3

func load_goblin(gob_posx,gob_posy):
	
	
	const goblin = preload("res://goblin.tscn")
	var new_goblin = goblin.instantiate()
	
	get_tree().current_scene.add_child(new_goblin)
	new_goblin.position.x = gob_posx
	new_goblin.position.y = gob_posy
	
	

func text_in_box():
	$Camera2D/textbox/Text.text = $"/root/Global".assigned_text
	

func _process(_delta: float) -> void:
	var dash = Input.is_action_just_pressed("dash")
	if dash == true:
		move_speed = 12
	
	if current_text != $"/root/Global".assigned_text:
		text_in_box()
		current_text = $"/root/Global".assigned_text
	
	$Camera2D.position = $player.position
	var move_right = Input.is_action_just_pressed("Move_right")
	var move_left = Input.is_action_just_pressed("Move_left")
	var move_up = Input.is_action_just_pressed("Move_up")
	var move_down = Input.is_action_just_pressed("Move_down")
	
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
					enemie.global_position.x += 10000
					await get_tree().create_timer(0.25)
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
		
		$"/root/Global".reset = false
		$"/root/Global".in_combat = false
		$"/root/Global".assigned_text = ""
		$"/root/Global".enemies = []
	
